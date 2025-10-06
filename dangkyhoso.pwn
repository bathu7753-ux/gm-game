#include <YSI\y_hooks>

// ======================================================================
// === MAU SAC PHONG CACH BAR (Dung trong SM) ============
// ======================================================================
#define BAR_PINK                 0xFF69B4FF
#define BAR_CYAN                 0x00FFFFFF
#define BAR_PURPLE               0x800080FF
#define BAR_ORANGE               0xFFA500FF
#define BAR_WHITE                0xFFFFFFFF
#define BAR_LIME                 0x00FF00FF
#define BAR_RED                  0xFF0000FF
#define BAR_SILVER               0xC0C0C0FF
#define BAR_YELLOW               0xFFFF00FF
#define BAR_BLUE                 0x00BFFFFF

// === MA NHUNG DUNG TRONG DIALOG/TEXTDRAW (chuoi {RRGGBB}) ============
#define BAR_PINK_HEX             "{FF69B4}"
#define BAR_CYAN_HEX             "{00FFFF}"
#define BAR_PURPLE_HEX           "{800080}"
#define BAR_ORANGE_HEX           "{FFA500}"
#define BAR_WHITE_HEX            "{FFFFFF}"
#define BAR_LIME_HEX             "{00FF00}"
#define BAR_RED_HEX              "{FF0000}"
#define BAR_SILVER_HEX           "{C0C0C0}"
#define BAR_YELLOW_HEX           "{FFFF00}"
#define BAR_BLUE_HEX             "{00BFFF}"

// ======================================================================
// === HANG SO & BIEN TOAN CUC =========================================
// ======================================================================
#define DIALOG_INTRODUCTORY      7343
#define DIALOG_OCCUPATION_INPUT  7344 // ID dialog mới cho phần nhập nghề nghiệp
#define MIN_PLAYER_AGE           13

// Các mức đánh giá tư duy
#define MATH_SCORE_EXCELLENT     100
#define MATH_SCORE_GOOD          80
#define MATH_SCORE_AVERAGE       50
#define MATH_SCORE_POOR          0

/*new g_iIntroState[MAX_PLAYERS];
new g_discord[MAX_PLAYERS][512];
new g_iBirthYear[MAX_PLAYERS], g_iBirthMonth[MAX_PLAYERS], g_iBirthDay[MAX_PLAYERS];
new g_sDescription[MAX_PLAYERS][256];
new g_iGender[MAX_PLAYERS]; // 0: Undefined, 1: Male, 2: Female, 3: Other
new g_sNationality[MAX_PLAYERS][32];
new g_iSkinID[MAX_PLAYERS];
new g_sEmail[MAX_PLAYERS][64];
new g_sOccupation[MAX_PLAYERS][64];
new g_iMathScore[MAX_PLAYERS]; // Biến mới để lưu điểm tư duy

// Global stats
new g_iLosSantosChooses = 0;
new g_iSanFierroChooses = 0;
new g_iLasVenturasChooses = 0;*/

// ======================================================================
// === HAM HO TRO (UTILS) ===============================================
// ======================================================================
stock bool:IsLeapYear(year) {
    return ((year % 4 == 0 && year % 100 != 0) || (year % 400 == 0));
}

stock IsValidDate(year, month, day) {
    if (month < 1 || month > 12) return false;
    if (day < 1 || day > 31) return false;

    switch (month) {
        case 2: return IsLeapYear(year) ? (day <= 29) : (day <= 28);
        case 4, 6, 9, 11: return (day <= 30);
    }
    return true;
}

// ======================================================================
// === HAM HIEN THI DIALOG ==============================================
// ======================================================================
stock ShowIntroDialog(playerid) {
    new s_buffer[2048];
    new i_currentYear, i_currentMonth, i_currentDay;
    getdate(i_currentYear, i_currentMonth, i_currentDay);

    switch (g_iIntroState[playerid]) {
        case 0: { // Buoc 0: Gioi thieu
            format(s_buffer, sizeof(s_buffer),
                BAR_CYAN_HEX "Chao mung ban, %s, den voi thanh pho day mau sac!\n\
                "BAR_WHITE_HEX "Hay bat dau hanh trinh cua ban bang cach tao ho so ca nhan.\n\
                "BAR_YELLOW_HEX "Nhan 'Tiep Tuc' de kham pha the gioi nay.",
                GetPlayerNameEx(playerid));
            ShowPlayerDialog(playerid, DIALOG_INTRODUCTORY, DIALOG_STYLE_MSGBOX,
                BAR_PINK_HEX "SU KHOI DAU TUYET VOI",
                s_buffer, "Tiep Tuc", "Thoat");
        }
        case 1: { // Buoc 1: Quoc tich
            new i_total = g_iLosSantosChooses + g_iSanFierroChooses + g_iLasVenturasChooses;
            new i_ls = (i_total > 0) ? (g_iLosSantosChooses * 100 / i_total) : 0;
            new i_sf = (i_total > 0) ? (g_iSanFierroChooses * 100 / i_total) : 0;
            new i_lv = (i_total > 0) ? (g_iLasVenturasChooses * 100 / i_total) : 0;

            format(s_buffer, sizeof(s_buffer),
                BAR_BLUE_HEX "No.\t" BAR_YELLOW_HEX "Quoc tich\t" BAR_LIME_HEX "So nguoi\t" BAR_PURPLE_HEX "Ty le\n\
                1\tLos Santos\t%d\t%d%%\n\
                2\tSan Fierro\t%d\t%d%%\n\
                3\tLas Venturas\t%d\t%d%%",
                g_iLosSantosChooses, i_ls,
                g_iSanFierroChooses, i_sf,
                g_iLasVenturasChooses, i_lv);
            ShowPlayerDialog(playerid, DIALOG_INTRODUCTORY, DIALOG_STYLE_TABLIST_HEADERS,
                BAR_PINK_HEX "CHON QUOC TICH",
                s_buffer, "Xac nhan", "Quay lai");
        }
        case 2: { // Buoc 2: Nam sinh
            format(s_buffer, sizeof(s_buffer),
                BAR_WHITE_HEX "Nhap nam sinh cua ban.\n\
                "BAR_ORANGE_HEX "(Toi thieu %d tuoi, nam hien tai: %d)",
                MIN_PLAYER_AGE, i_currentYear);
            ShowPlayerDialog(playerid, DIALOG_INTRODUCTORY, DIALOG_STYLE_INPUT,
                BAR_PINK_HEX "NAM SINH",
                s_buffer, "Tiep tuc", "Quay lai");
        }
        case 3: { // Buoc 3: Thang sinh
            s_buffer[0] = '\0';
            for (new i = 1; i <= 12; i++) {
                format(s_buffer, sizeof(s_buffer), "%s" BAR_LIME_HEX "%d. " BAR_WHITE_HEX "Thang %d\n", s_buffer, i, i);
            }
            ShowPlayerDialog(playerid, DIALOG_INTRODUCTORY, DIALOG_STYLE_LIST,
                BAR_PINK_HEX "THANG SINH",
                s_buffer, "Chon", "Quay lai");
        }
        case 4: { // Buoc 4: Ngay sinh
            new i_days;
            switch (g_iBirthMonth[playerid]) {
                case 2: i_days = IsLeapYear(g_iBirthYear[playerid]) ? 29 : 28;
                case 4, 6, 9, 11: i_days = 30;
                default: i_days = 31;
            }
            s_buffer[0] = '\0';
            for (new i = 1; i <= i_days; i++) {
                format(s_buffer, sizeof(s_buffer), "%s" BAR_LIME_HEX "%d. " BAR_WHITE_HEX "Ngay %d\n", s_buffer, i, i);
            }
            ShowPlayerDialog(playerid, DIALOG_INTRODUCTORY, DIALOG_STYLE_LIST,
                BAR_PINK_HEX "NGAY SINH",
                s_buffer, "Chon", "Quay lai");
        }
        case 5: { // Buoc 5: Miêu tả bản thân
            format(s_buffer, sizeof(s_buffer),
                BAR_WHITE_HEX "Hay mieu ta ve ban than Ban trong mot vai dong.\n\
                "BAR_ORANGE_HEX "(Vi du: la mot nguoi than thien, thich giup do nguoi khac...)\n\
                "BAR_YELLOW_HEX "Ban co the de trong neu hong muon nhap nha.");
            ShowPlayerDialog(playerid, DIALOG_INTRODUCTORY, DIALOG_STYLE_INPUT,
                BAR_PINK_HEX "MIEU TA BAN THAN",
                s_buffer, "Tiep tuc", "Quay lai");
        }
        case 6: { // Buoc 6: Gioi tinh
            format(s_buffer, sizeof(s_buffer),
                BAR_BLUE_HEX "1. " BAR_WHITE_HEX "Nam\n\
                "BAR_BLUE_HEX "2. " BAR_WHITE_HEX "Nu\n\
                "BAR_BLUE_HEX "3. " BAR_WHITE_HEX "Khac");
            ShowPlayerDialog(playerid, DIALOG_INTRODUCTORY, DIALOG_STYLE_LIST,
                BAR_PINK_HEX "GIOI TINH",
                s_buffer, "Chon", "Quay lai");
        }
        case 7: { // Buoc 7: Nghe nghiep
            format(s_buffer, sizeof(s_buffer),
                BAR_LIME_HEX "1. " BAR_WHITE_HEX "Canh sat\n\
                "BAR_LIME_HEX "2. " BAR_WHITE_HEX "Bac si\n\
                "BAR_LIME_HEX "3. " BAR_WHITE_HEX "Linh cuu hoa\n\
                "BAR_LIME_HEX "4. " BAR_WHITE_HEX "Tho sua xe\n\
                "BAR_LIME_HEX "5. " BAR_WHITE_HEX "Khac (Nhap tay)");
            ShowPlayerDialog(playerid, DIALOG_INTRODUCTORY, DIALOG_STYLE_LIST,
                BAR_PINK_HEX "NGHE NGHIEP MONG MUON",
                s_buffer, "Chon", "Quay lai");
        }
        case 8: { // Buoc 8: Trang phuc (skin)
            ShowModelSelectionMenu(playerid, SkinList, "Thay quan ao cua ban.");
            SCM(playerid, -1, "Hay chon trang phuc cua ban trong menu ben duoi:");
        }
        case 9: { // Buoc 9: Email
            format(s_buffer, sizeof(s_buffer),
                BAR_WHITE_HEX "Vui long nhap email cua ban.");
            ShowPlayerDialog(playerid, DIALOG_INTRODUCTORY, DIALOG_STYLE_INPUT,
                BAR_PINK_HEX "EMAIL",
                s_buffer, "Xac nhan", "Quay lai");
        }
        case 10: { // Buoc 10: Luat
            format(s_buffer, sizeof(s_buffer),
                BAR_LIME_HEX "# ======== Quy dinh co ban ===========:\n\
                1. " BAR_WHITE_HEX "Khong su dung phan mem gian lan (hacks).\n\
                2. " BAR_WHITE_HEX "Ton trong tat ca nguoi choi khac.\n\
                3. " BAR_WHITE_HEX "Tuan thu luat choi Roleplay nghiem tuc.\n\n\
                # " BAR_WHITE_HEX "========== Lenh co ban ============.\n\
                4. " BAR_WHITE_HEX "{ffff00}/yeucautrogiup {ffffff}: De duoc admin ho tro.\n\
                5. " BAR_WHITE_HEX "{ffff00}/thuexe {ffffff}: De thue xe khap moi noi.\n\
                6. " BAR_WHITE_HEX "{ffff00}/map {ffffff}: De tim duong, viec lam hoac moi thu.\n\
                7. " BAR_WHITE_HEX "{ffff00}/datpizza {ffffff}: De mua do an, mau, giap nhanh chong khi co nhan vien.");
            ShowPlayerDialog(playerid, DIALOG_INTRODUCTORY, DIALOG_STYLE_MSGBOX,
                BAR_PINK_HEX "LUAT LE - TRO GIUP",
                s_buffer, "Dong y", "Khong dong y");
        }
        case 11: { // Buoc 11: Toan hoc
            new i_num1 = random(100) + 1, i_num2 = random(100) + 1;
            while (i_num1 + i_num2 > 200) {
                i_num1 = random(100) + 1;
                i_num2 = random(100) + 1;
            }
            SetPVarInt(playerid, "IntroMathResult", i_num1 + i_num2);
            format(s_buffer, sizeof(s_buffer), "Hay giai bai toan: " BAR_YELLOW_HEX "%d + %d = ?\n\
                "BAR_WHITE_HEX "Bai toan nay se danh gia tu duy de chon ban vao Faction.", i_num1, i_num2);
            ShowPlayerDialog(playerid, DIALOG_INTRODUCTORY, DIALOG_STYLE_INPUT,
                BAR_PINK_HEX "THU THACH TRI TUE",
                s_buffer, "Hoan tat", "Quay lai");
        }
        case 12: { // Buoc 12: Hoan tat
            new s_genderText[16];
            switch (g_iGender[playerid]) {
                case 1: s_genderText = "Nam";
                case 2: s_genderText = "Nu";
                case 3: s_genderText = "Khac";
                default: s_genderText = "Khong xac dinh";
            }
            new s_mathRank[32];
            if (g_iMathScore[playerid] >= MATH_SCORE_EXCELLENT) format(s_mathRank, sizeof(s_mathRank), "Tot");
            else if (g_iMathScore[playerid] >= MATH_SCORE_GOOD) format(s_mathRank, sizeof(s_mathRank), "Kha");
            else if (g_iMathScore[playerid] >= MATH_SCORE_AVERAGE) format(s_mathRank, sizeof(s_mathRank), "Trung binh");
            else format(s_mathRank, sizeof(s_mathRank), "Kem");

            format(s_buffer, sizeof(s_buffer),
                BAR_LIME_HEX "Chuc mung, ban da hoan tat ho so!\n\n\
                "BAR_WHITE_HEX "- Quoc tich: " BAR_YELLOW_HEX "%s\n\
                "BAR_WHITE_HEX "- Ngay sinh: " BAR_YELLOW_HEX "%d/%d/%d\n\
                "BAR_WHITE_HEX "- Mieu ta: " BAR_YELLOW_HEX "%s\n\
                "BAR_WHITE_HEX "- Gioi tinh: " BAR_YELLOW_HEX "%s\n\
                "BAR_WHITE_HEX "- Nghe nghiep mong muon: " BAR_YELLOW_HEX "%s\n\
                "BAR_WHITE_HEX "- Trang phuc: " BAR_YELLOW_HEX "%d\n\
                "BAR_WHITE_HEX "- Email: " BAR_YELLOW_HEX "%s\n\
                "BAR_WHITE_HEX "- Tu duy: " BAR_YELLOW_HEX "%s (%d%%)\n",
                g_sNationality[playerid],
                g_iBirthDay[playerid], g_iBirthMonth[playerid], g_iBirthYear[playerid],
                g_sDescription[playerid],
                s_genderText,
                g_sOccupation[playerid],
                g_iSkinID[playerid],
                g_sEmail[playerid],
                s_mathRank, g_iMathScore[playerid]);
            ShowPlayerDialog(playerid, DIALOG_INTRODUCTORY, DIALOG_STYLE_MSGBOX,
                BAR_PINK_HEX "SAN SANG KHOI HANH",
                s_buffer, "Vao game", "Chinh sua");

            
            format(g_discord[playerid], 512,
                "Họ và tên: %s\n\n\
                - Quốc tịch: %s\n\
                - Ngày sinh: %d/%d/%d\n\
                - Miêu tả bản thân: %s\n\
                - Giới tính: %s\n\
                - Nghề nghiệp mong muốn: %s\n\
                - Trang phục: %d\n\
                - Email: %s\n\
                - Khả năng tư duy: %s (%d%%)\n",
                GetPlayerNameEx(playerid),
                g_sNationality[playerid],
                g_iBirthDay[playerid], g_iBirthMonth[playerid], g_iBirthYear[playerid],
                g_sDescription[playerid],
                s_genderText,
                g_sOccupation[playerid],
                g_iSkinID[playerid],
                g_sEmail[playerid],
                s_mathRank, g_iMathScore[playerid]);


    format(PlayerInfo[playerid][pTuduy], 32, "%s %d%%", s_mathRank, g_iMathScore[playerid]);
        }
    }
    return 1;
}

// ======================================================================
// === LENH /intro ======================================================
// ======================================================================
/*CMD:intro(playerid) {
    g_iIntroState[playerid] = 0;
    ShowIntroDialog(playerid);
    return 1;
}*/

// ======================================================================
// === XU LY DIALOG RESPONSE ============================================
// ======================================================================
hook OnDialogResponse(playerid, dialogid, response, listitem, inputtext[]) {
    // Xử lý dialog chính
    if (dialogid == DIALOG_INTRODUCTORY) {
        if (!response) {
            if (g_iIntroState[playerid] > 0) {
                g_iIntroState[playerid]--;
                ShowIntroDialog(playerid);
            } else {
                 ShowIntroDialog(playerid);
            }
            return 1;
        }

        switch (g_iIntroState[playerid]) {
            case 0: { g_iIntroState[playerid]++; ShowIntroDialog(playerid); }
            case 1: {
                if (listitem == 0) { format(g_sNationality[playerid], 32, "Los Santos"); g_iLosSantosChooses++; PlayerInfo[playerid][pNation] = 0;}
                else if (listitem == 1) { format(g_sNationality[playerid], 32, "San Fierro"); g_iSanFierroChooses++; PlayerInfo[playerid][pNation] = 1;}
                else if (listitem == 2) { format(g_sNationality[playerid], 32, "Las Venturas"); g_iLasVenturasChooses++; PlayerInfo[playerid][pNation] = 2;}
                else return 1;
                SM(playerid, BAR_LIME, "[THONG TIN] Quoc tich cua ban: %s", g_sNationality[playerid]);
                g_iIntroState[playerid]++;
                ShowIntroDialog(playerid);
            }
            case 2: {
                new i_year = strval(inputtext), i_currentYear;
                getdate(i_currentYear);
                if (i_year < (i_currentYear - 100) || i_year > (i_currentYear - MIN_PLAYER_AGE)) {
                    SM(playerid, BAR_RED, "Nam sinh khong hop le! Vui long nhap lai.");
                    ShowIntroDialog(playerid);
                    return 1;
                }
                g_iBirthYear[playerid] = i_year;
                SM(playerid, BAR_LIME, "Nam sinh: %d", i_year);
                g_iIntroState[playerid]++;
                ShowIntroDialog(playerid);
            }
            case 3: {
                g_iBirthMonth[playerid] = listitem + 1;
                SM(playerid, BAR_LIME, "Thang sinh: %d", g_iBirthMonth[playerid]);
                g_iIntroState[playerid]++;
                ShowIntroDialog(playerid);
            }
            case 4: {
                new i_days;
                switch(g_iBirthMonth[playerid]) {
                    case 2: i_days = IsLeapYear(g_iBirthYear[playerid]) ? 29 : 28;
                    case 4, 6, 9, 11: i_days = 30;
                    default: i_days = 31;
                }
                if (listitem + 1 > i_days) {
                    SM(playerid, BAR_RED, "Ngay sinh khong hop le voi thang da chon! Vui long thu lai.");
                    ShowIntroDialog(playerid);
                    return 1;
                }
                g_iBirthDay[playerid] = listitem + 1;
                SM(playerid, BAR_LIME, "Ngay sinh: %d", g_iBirthDay[playerid]);
                g_iIntroState[playerid]++;
                ShowIntroDialog(playerid);
            }
            case 5: {
                if (strlen(inputtext) > 0) {
                    format(g_sDescription[playerid], sizeof(g_sDescription), "%s", inputtext);
                    SM(playerid, BAR_LIME, "[THONG TIN] Mieu ta: %s", g_sDescription[playerid]);
                } else {
                    format(g_sDescription[playerid], sizeof(g_sDescription), "Chua co mieu ta.");
                    SM(playerid, BAR_YELLOW, "[THONG TIN] Ban da bo qua phan mieu ta.");
                }
                g_iIntroState[playerid]++;
                ShowIntroDialog(playerid);
            }
            case 6: { g_iGender[playerid] = listitem + 1; g_iIntroState[playerid]++; ShowIntroDialog(playerid); }
            case 7: {
                switch (listitem) {
                    case 0: format(g_sOccupation[playerid], 64, "Canh sat");
                    case 1: format(g_sOccupation[playerid], 64, "Bac si");
                    case 2: format(g_sOccupation[playerid], 64, "Linh cuu hoa");
                    case 3: format(g_sOccupation[playerid], 64, "Tho sua xe");
                    case 4: {
                        ShowPlayerDialog(playerid, DIALOG_OCCUPATION_INPUT, DIALOG_STYLE_INPUT,
                            BAR_PINK_HEX "NGHE NGHIEP KHAC",
                            BAR_WHITE_HEX "Nhap ten nghe nghiep mong muon cua ban:", "Xac nhan", "Quay lai");
                        return 1; // Dừng xử lý dialog hiện tại và chờ dialog mới
                    }
                }
                SM(playerid, BAR_LIME, "Nghe nghiep: %s", g_sOccupation[playerid]);
                g_iIntroState[playerid]++;
                ShowIntroDialog(playerid);
            }
            case 8: {
                /*new i_skin = strval(inputtext);
                if (i_skin < 1 || i_skin > 299) {
                    SM(playerid, BAR_RED, "ID trang phuc khong hop le! Vui long nhap lai.");
                    ShowIntroDialog(playerid);
                    return 1;
                }
                g_iSkinID[playerid] = i_skin;
                SetPlayerSkin(playerid, i_skin);
                SM(playerid, BAR_LIME, "Trang phuc da chon: %d", i_skin);
                g_iIntroState[playerid]++;
                ShowIntroDialog(playerid);*/
            }
            case 9: {
                if (strlen(inputtext) < 5 || strfind(inputtext, "@", true) == -1 || strfind(inputtext, ".", true) == -1) {
                    SM(playerid, BAR_RED, "Email khong hop le! Vui long nhap lai.");
                    ShowIntroDialog(playerid);
                    return 1;
                }
                format(g_sEmail[playerid], 64, "%s", inputtext);
                SM(playerid, BAR_LIME, "Email: %s", g_sEmail[playerid]);
                g_iIntroState[playerid]++;
                ShowIntroDialog(playerid);
            }
            case 10: {
                if (!response) {
                    SM(playerid, BAR_RED, "Ban phai dong y voi luat de tiep tuc.");
                    return 1;
                }
                g_iIntroState[playerid]++;
                ShowIntroDialog(playerid);
            }
            case 11: {
                new i_answer = strval(inputtext), i_correct = GetPVarInt(playerid, "IntroMathResult");
                new Float:f_score;

                if (i_answer < 0) {
                    i_answer = -i_answer;
                }

                if (i_correct == 0) {
                    f_score = 0.0;
                    if (i_answer == 0) {
                        f_score = 100.0;
                    }
                } else {
                    if (i_answer <= i_correct) {
                        f_score = float(i_answer) / float(i_correct) * 100.0;
                    } else {
                        f_score = float(i_correct) / float(i_answer) * 100.0;
                    }
                }
                
                g_iMathScore[playerid] = floatround(f_score);
                
                if (g_iMathScore[playerid] > 100) {
                    g_iMathScore[playerid] = 100;
                }

                if (g_iMathScore[playerid] >= MATH_SCORE_EXCELLENT) {
                    SM(playerid, BAR_LIME, "Tuyet voi! Ban co tu duy rat Tot! (100%%)");
                } else if (g_iMathScore[playerid] >= MATH_SCORE_GOOD) {
                    SM(playerid, BAR_LIME, "Ket qua kha tot, tu duy cua Ban la Kha! (%d%%)", g_iMathScore[playerid]);
                } else if (g_iMathScore[playerid] >= MATH_SCORE_AVERAGE) {
                    SM(playerid, BAR_YELLOW, "Tu duy cua Ban o muc Trung binh. (%d%%)", g_iMathScore[playerid]);
                } else {
                    SM(playerid, BAR_RED, "Ket qua chua tot, tu duy cua Ban con Kem. (%d%%)", g_iMathScore[playerid]);
                }

                DeletePVar(playerid, "IntroMathResult");
                g_iIntroState[playerid]++;
                ShowIntroDialog(playerid);
            }
            case 12: {
                SM(playerid, BAR_LIME, "[SERVER] Ho so cua ban da duoc hoan tat! Chao mung ban den voi the gioi cua chung toi.");
                g_iIntroState[playerid] = 0;
                if(PlayerInfo[playerid][pTut] == 0)
                    NationSel_HandleNationSelection(playerid);

                new DCC_Embed:embed = DCC_CreateEmbed();
        
                DCC_SetEmbedTitle(embed, "THÔNG TIN HỒ SƠ");
                DCC_SetEmbedDescription(embed, g_discord[playerid]);
                DCC_SetEmbedColor(embed, 0xFF0000); // đỏ
                DCC_SetEmbedThumbnail(embed, "https://sf-static.upanhlaylink.com/img/image_202508305a49043ff65b35a768de8e524ddb9327.jpg"); // logo server hoặc icon trophy

                DCC_SendChannelEmbedMessage(DCC_FindChannelById("1412265716656115824"), embed);
                DCC_DeleteEmbed(embed);

                luuthongtin(playerid);

            }
        }
    }
    // Xử lý dialog nhập nghề nghiệp riêng
    else if (dialogid == DIALOG_OCCUPATION_INPUT) {
        if (response) {
            if (strlen(inputtext) > 0) {
                format(g_sOccupation[playerid], 64, "%s", inputtext);
                SM(playerid, BAR_LIME, "Nghe nghiep da chon: %s", g_sOccupation[playerid]);
                g_iIntroState[playerid]++; // Tăng state lên bước tiếp theo
            } else {
                SM(playerid, BAR_RED, "Ten nghe nghiep hong duoc de trong nha anh.");
                ShowPlayerDialog(playerid, DIALOG_OCCUPATION_INPUT, DIALOG_STYLE_INPUT,
                    BAR_PINK_HEX "NGHE NGHIEP KHAC",
                    BAR_WHITE_HEX "Nhap ten nghe nghiep mong muon cua ban:", "Xac nhan", "Quay lai");
                return 1;
            }
        } else {
            g_iIntroState[playerid]--;
        }
        ShowIntroDialog(playerid);
        return 1;
    }

    return 0;
}

// ======================================================================
// === KHI PLAYER VAO GAME ==============================================
// ======================================================================
stock chuanbidulieu(playerid) {
    g_iIntroState[playerid] = 0;
    // Reset cac bien khi nguoi choi vao
    g_iBirthYear[playerid] = 0; g_iBirthMonth[playerid] = 0; g_iBirthDay[playerid] = 0;
    g_sDescription[playerid][0] = '\0';
    g_iGender[playerid] = 0; g_iSkinID[playerid] = 0;
    g_sNationality[playerid][0] = '\0';
    g_sEmail[playerid][0] = '\0';
    g_sOccupation[playerid][0] = '\0';
    g_iMathScore[playerid] = 0; // reset bien moi
    return 1;
}

stock luuthongtin(playerid)
{
    PlayerInfo[playerid][pSex] = g_iGender[playerid];
    format(PlayerInfo[playerid][pEmail], 128, "%s", g_sEmail[playerid]);
    PlayerInfo[playerid][pdadangky] = 1;
    format(PlayerInfo[playerid][pBirthDate], 11, "%02d-%02d-%d",   g_iBirthDay[playerid], g_iBirthMonth[playerid], g_iBirthYear[playerid]);
    return 1;
}