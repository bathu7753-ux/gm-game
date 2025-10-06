#include "YSI\y_hooks"

//==============================================================================
//  [GEMINI] CAC TUY CHINH MOI
//==============================================================================

// Dinh nghia do kho
#define DIALOG_DIFFICULTY_CHOICE 30130
enum e_Difficulty { DIFFICULTY_NORMAL = 1, DIFFICULTY_HARD, DIFFICULTY_SUPER_HARD }

// Dinh nghia phan thuong theo do kho
#define REWARD_NORMAL 50000 // NHIEM VU THUONG 50k
#define REWARD_HARD 150000 // NHIEM VU kHO 150k
#define REWARD_SUPER_HARD 200000 // NHIEM VU SIEU KHO 200k đúng ý chưa roi 

new g_MissionDifficulty[MAX_PLAYERS];
new p_ChosenDifficulty[MAX_PLAYERS];

//==============================================================================
//  Cac tuy chinh chinh
//==============================================================================

#define SATTHU_VUKHI_1 3
#define SATTHU_VUKHI_2 4
#define SATTHU_VUKHI_3 5
#define SATTHU_VUKHI_4 8

//==============================================================================
// Cac dinh nghia cho he thong Pickup & Tieu Huy Vu Khi
//==============================================================================

#define WEAPON_PICKUP_MODEL 1220
#define MAX_WEAPON_PICKUPS 50
#define MAX_DESTRUCTION_SITES 10

// Bien cho he thong Pickup (Nhan vu khi)
new g_WeaponPickup_Object[MAX_WEAPON_PICKUPS];
new Text3D:g_WeaponPickup_Text[MAX_WEAPON_PICKUPS];
new g_WeaponPickup_Timer[MAX_WEAPON_PICKUPS];
new g_WeaponPickup_TimeLeft[MAX_WEAPON_PICKUPS];
new bool:g_WeaponPickup_Active[MAX_WEAPON_PICKUPS];
new g_WeaponPickup_OwnerID[MAX_PLAYERS];
new g_WeaponPickup_WeaponID[MAX_PLAYERS];
new Float:g_WeaponPickup_X[MAX_WEAPON_PICKUPS], Float:g_WeaponPickup_Y[MAX_WEAPON_PICKUPS], Float:g_WeaponPickup_Z[MAX_WEAPON_PICKUPS];

// Bien cho he thong Tieu huy hen gio
new g_Destruction_Object[MAX_DESTRUCTION_SITES];
new Text3D:g_Destruction_Text[MAX_DESTRUCTION_SITES];
new g_Destruction_Timer[MAX_DESTRUCTION_SITES];
new g_Destruction_TimeLeft[MAX_DESTRUCTION_SITES];
new bool:g_Destruction_Active[MAX_DESTRUCTION_SITES];
new Float:g_Destruction_X[MAX_DESTRUCTION_SITES], Float:g_Destruction_Y[MAX_DESTRUCTION_SITES], Float:g_Destruction_Z[MAX_DESTRUCTION_SITES];

//==============================================================================
//  Vi tri ngau nhien
//==============================================================================

new Float:ViTriNgauNhien[][3] =
{
    {1531.42, -1828.47, 13.54}, {1738.23, -1782.28, 13.52}, {1882.86, -1432.63, 10.35},
    {1882.86, -1432.63, 10.35}, {2151.47, -1181.09, 23.82}, {2260.68, -1424.02, 24.00},
    {2415.12, -1698.57, 13.78}, {2603.42, -1889.61, 3.85}
};

//==============================================================================
//  Cac bien toan cuc
//==============================================================================

new SoLanCanhBao[MAX_PLAYERS];
new SoMucTieuDaDiet[MAX_PLAYERS];
new LoaiNhiemVu[MAX_PLAYERS];
new NpcGiaoViecActor;
new Float:g_MissionCheckpoint[MAX_PLAYERS][3]; // [GEMINI] BIEN MOI: Luu vi tri tap ket nhiem vu

//==============================================================================
//  BIEN HE THONG DOI
//==============================================================================
#define KHONG_TEAM -1
#define MAX_TEAM_TARGETS 50
new g_TeamID[MAX_PLAYERS];
new g_TeamLeader[MAX_PLAYERS];
new g_TeamInvite[MAX_PLAYERS];
new g_TeamTargetsLeft[MAX_PLAYERS];
new g_TeamWeaponPickupsLeft[MAX_PLAYERS];
new g_TeamTargetNPCs[MAX_PLAYERS][MAX_TEAM_TARGETS];

//==============================================================================
//  BIEN CHO SOLO
//==============================================================================
#define MAX_SOLO_TARGETS 20
new g_SoloTargetNPCs[MAX_PLAYERS][MAX_SOLO_TARGETS];
new g_SoloTargetsLeft[MAX_PLAYERS];

//==============================================================================
//  DIALOGS
//==============================================================================

#define DIALOG_MENU_SATTHU  30127
#define DIALOG_NHANVIEC     30128
#define DIALOG_TEAM_INVITE  30129

//==============================================================================
//  forward declaration
//==============================================================================

forward Float:LayKhoangCach(Float:x1, Float:y1, Float:z1, Float:x2, Float:y2, Float:z2);
forward UpdateWeaponPickupTimer(index);
forward SpawnMissionTargets(leader_or_playerid);
forward SendGlobalMessage(const message[], color);
forward StartTeamMission(leaderid);
forward StartSoloMission(playerid);
forward UpdateNPC_AI();
forward ProcessNPCAttackLogic(npcid, targetid);
forward FindClosestTeamMember(npcid, leaderid);
forward StartAutoWeaponDestruction(playerid);
forward UpdateDestructionTimer(index);
forward UpdateDestructionText(index);
forward DestroyWeaponDestruction(index);

//==============================================================================
//  OnGameModeInit / OnPlayerConnect
//==============================================================================

hook OnPlayerConnect(playerid)
{
    SoMucTieuDaDiet[playerid] = 0;
    ResetSatThu(playerid);
    p_ChosenDifficulty[playerid] = DIFFICULTY_NORMAL;
    return 1;
}

hook OnPlayerDisconnect(playerid, reason)
{
    if(g_TeamID[playerid] != KHONG_TEAM && NhiemVuHienTai[playerid] == 1)
    {
        new team_id = g_TeamID[playerid];
        new leaderid = g_TeamLeader[playerid];
        new pName[MAX_PLAYER_NAME];
        GetPlayerName(playerid, pName, sizeof(pName));

        new global_msg[144];
        format(global_msg, sizeof(global_msg), "{FF0000}[THAT BAI] {FFFFFF}Nhiem vu cua doi sat thu do %s dan dau da that bai do thanh vien %s thoat.", GetPlayerNameExt(leaderid), pName);
        SendGlobalMessage(global_msg, 0xFFFFFFFF);

        for(new i=0; i<MAX_PLAYERS; i++)
        {
            if(IsPlayerConnected(i) && g_TeamID[i] == team_id)
            {
                HuyNhiemVu(i);
                if(i != playerid) SendClientMessage(i, 0xFF0000FF, "[SAT THU]{FFFFFF} Mot thanh vien da thoat, nhiem vu that bai va doi da bi giai tan!");
                ResetSatThu(i);
            }
        }
    }
    SoMucTieuDaDiet[playerid] = 0;
    ResetSatThu(playerid);
    return 1;
}

hook OnGameModeInit()
{
    print("\n--------------------------------------");
    print("  Job Sat Thu (Phien ban Gemini) da duoc khoi dong!");
    print("--------------------------------------\n");

    new random_index = random(sizeof(ViTriNgauNhien));
    new Float:viTriX = ViTriNgauNhien[random_index][0];
    new Float:viTriY = ViTriNgauNhien[random_index][1];
    new Float:viTriZ = ViTriNgauNhien[random_index][2];

    NpcGiaoViecActor = CreateActor(1+random(299), 1969.89, -1235.47, 20.04, float(random(360)));
    CreateDynamic3DTextLabel("{00FF00}Job Sat Thu\n{FFFFFF}Dung lenh /Xinviec de bat dau", 0xFFFFFFFF, 1969.89, -1235.47, 20.04, 50.0, INVALID_PLAYER_ID, INVALID_VEHICLE_ID, 0, -1, -1, -1, 50.0);

    for(new i = 0; i < MAX_PLAYERS; i++)
    {
        g_TeamID[i] = KHONG_TEAM;
        p_ChosenDifficulty[i] = DIFFICULTY_NORMAL;
    }
    for(new i = 0; i < MAX_WEAPON_PICKUPS; i++) g_WeaponPickup_Active[i] = false;
    for(new i = 0; i < MAX_DESTRUCTION_SITES; i++) g_Destruction_Active[i] = false;

    SetTimer("UpdateNPC_AI", 1000, true);

    return 1;
}

// ==================  HAM XU LY AI CHO NPC ==================
public UpdateNPC_AI()
{
    for (new playerid = 0; playerid < MAX_PLAYERS; playerid++)
    {
        if (!IsPlayerConnected(playerid) || NhiemVuHienTai[playerid] != 1 || LoaiNhiemVu[playerid] != 2) continue;

        if (g_TeamID[playerid] == KHONG_TEAM)
        {
            for(new i = 0; i < MAX_SOLO_TARGETS; i++)
            {
                 new npcid = g_SoloTargetNPCs[playerid][i];
                 if (FCNPC_IsValid(npcid)) ProcessNPCAttackLogic(npcid, playerid);
            }
        }
        else if (g_TeamLeader[playerid] == playerid)
        {
            new leaderid = playerid;
            for (new i = 0; i < MAX_TEAM_TARGETS; i++)
            {
                new npcid = g_TeamTargetNPCs[leaderid][i];
                if (FCNPC_IsValid(npcid))
                {
                    new targetid = FindClosestTeamMember(npcid, leaderid);
                    if(IsPlayerConnected(targetid)) ProcessNPCAttackLogic(npcid, targetid);
                }
            }
        }
    }
    return 1;
}

public ProcessNPCAttackLogic(npcid, targetid)
{
    new Float:npcX, Float:npcY, Float:npcZ;
    new Float:playerX, Float:playerY, Float:playerZ;

    FCNPC_GetPosition(npcid, npcX, npcY, npcZ);
    GetPlayerPos(targetid, playerX, playerY, playerZ);

    new Float:distance = LayKhoangCach(npcX, npcY, npcZ, playerX, playerY, playerZ);

    if (distance > 2.0)
    {
        FCNPC_StopAim(npcid);
        FCNPC_StopAttack(npcid);
        FCNPC_GoToPlayer(npcid, targetid, FCNPC_MOVE_TYPE_RUN);
    }
    else
    {
        FCNPC_Stop(npcid);
        FCNPC_AimAtPlayer(npcid, targetid);

        new weapon = FCNPC_GetWeapon(npcid);
        if (!(weapon >= 22 && weapon <= 38))
        {
            FCNPC_MeleeAttack(npcid);
        }
        else
        {
            FCNPC_TriggerWeaponShot(npcid, weapon, BULLET_HIT_TYPE_PLAYER, targetid, playerX, playerX, playerX);
        }
    }
}

public FindClosestTeamMember(npcid, leaderid)
{
    new closest_playerid = -1;
    new Float:min_distance = 9999.0;
    new teamid = g_TeamID[leaderid];

    new Float:npcX, Float:npcY, Float:npcZ;
    FCNPC_GetPosition(npcid, npcX, npcY, npcZ);

    for (new playerid = 0; playerid < MAX_PLAYERS; playerid++)
    {
        if (IsPlayerConnected(playerid) && g_TeamID[playerid] == teamid)
        {
            new Float:playerX, Float:playerY, Float:playerZ;
            GetPlayerPos(playerid, playerX, playerY, playerZ);
            new Float:distance = LayKhoangCach(npcX, npcY, npcZ, playerX, playerY, playerZ);

            if (distance < min_distance)
            {
                min_distance = distance;
                closest_playerid = playerid;
            }
        }
    }
    return closest_playerid;
}
// ====================================================================

//==============================================================================
//  Callbacks
//==============================================================================

hook OnPlayerEnterCheckpoint(playerid)
{
    if(CP[playerid] == 3030) 
    {
        SpawnMissionTargets(playerid);
        DisablePlayerCheckpoint(playerid);
    }
    return 1;
}

hook OnPlayerDeath(playerid, killerid, reason)
{
    if (NhiemVuHienTai[playerid] == 1)
    {
        new global_msg[144];
        if(g_TeamID[playerid] != KHONG_TEAM)
        {
            new team_id = g_TeamID[playerid];
            new leaderid = g_TeamLeader[playerid];

            format(global_msg, sizeof(global_msg), "{FF0000}[THAT BAI] {FFFFFF}Nhiem vu cua doi sat thu do %s dan dau da that bai do mot thanh vien bi tieu diet.", GetPlayerNameExt(leaderid));
            SendGlobalMessage(global_msg, 0xFFFFFFFF);

            for(new i=0; i<MAX_PLAYERS; i++)
            {
                if(IsPlayerConnected(i) && g_TeamID[i] == team_id)
                {
                    HuyNhiemVu(i);
                    SendClientMessage(i, 0xFF0000FF, "[SAT THU]{FFFFFF} Mot thanh vien trong doi da chet. Nhiem vu da that bai!");
                    ResetSatThu(i);
                }
            }
        }
        else
        {
            format(global_msg, sizeof(global_msg), "{FF0000}[THAT BAI] {FFFFFF}Sat thu %s da that bai trong nhiem vu.", GetPlayerNameExt(playerid));
            SendGlobalMessage(global_msg, 0xFFFFFFFF);

            HuyNhiemVu(playerid);
            SendClientMessage(playerid, 0xFF0000FF, "[SAT THU]{FFFFFF} Nhiem vu da that bai. Chuc anh may man lan sau!");
            ResetSatThu(playerid);
        }
    }
    return 1;
}

// Thêm hàm này vào đâu đó trong code của anh nha
forward DestroyNPC(npcid);
public DestroyNPC(npcid)
{
    if (FCNPC_IsValid(npcid))
    {
        FCNPC_Destroy(npcid);
    }
}

public FCNPC_OnDeath(npcid, killerid, reason)
{
    // Gọi hàm DestroyNPC sau 5 giây để xóa NPC vừa chết nha anh
    SetTimerEx("DestroyNPC", 1000, false, "i", npcid);
    if (!IsPlayerConnected(killerid)) return 1;

    new bool:isMissionTarget = false;
    new leaderid = -1;

    if (g_TeamID[killerid] == KHONG_TEAM)
    {
        if(NhiemVuHienTai[killerid] == 1)
        {
            for(new i=0; i<MAX_SOLO_TARGETS; i++)
            {
                if(g_SoloTargetNPCs[killerid][i] == npcid)
                {
                    g_SoloTargetNPCs[killerid][i] = 0;
                    isMissionTarget = true;
                    leaderid = killerid;
                    break;
                }
            }
        }
    }
    else
    {
        leaderid = g_TeamLeader[killerid];
        if(IsPlayerConnected(leaderid) && NhiemVuHienTai[leaderid] == 1)
        {
            for(new i=0; i<MAX_TEAM_TARGETS; i++)
            {
                if(g_TeamTargetNPCs[leaderid][i] == npcid)
                {
                    g_TeamTargetNPCs[leaderid][i] = 0;
                    isMissionTarget = true;
                    break;
                }
            }
        }
    }

    if(isMissionTarget)
    {
        SoMucTieuDaDiet[killerid]++;

        if(g_TeamID[killerid] == KHONG_TEAM)
        {
            g_SoloTargetsLeft[killerid]--;
            if(g_SoloTargetsLeft[killerid] <= 0)
            {
                new reward; // NÈ
                switch(g_MissionDifficulty[killerid])
                {
                    case DIFFICULTY_NORMAL: reward = REWARD_NORMAL;
                    case DIFFICULTY_HARD: reward = REWARD_HARD;
                    case DIFFICULTY_SUPER_HARD: reward = REWARD_SUPER_HARD;
                }

                new success_msg[128], global_msg[128];
                format(success_msg, sizeof(success_msg), "[SAT THU]{FFFFFF} CHUC MUNG! Anh da hoan thanh nhiem vu. Thuong: {00FF00}$%d", reward);
                SendClientMessage(killerid, 0x00FF00FF, success_msg);

                format(global_msg, sizeof(global_msg), "{00FF00}[THANH CONG] {FFFFFF}Sat thu %s da hoan thanh xuat sac nhiem vu!", GetPlayerNameExt(killerid));
                SendGlobalMessage(global_msg, 0xFFFFFFFF);

                if(CheckTangSao(killerid, 5)) TangTienDoHienTai(killerid);

                GivePlayerCash(killerid, reward); // SOLO NHẬN X1
                StartAutoWeaponDestruction(killerid);
                HuyNhiemVu(killerid);
                ResetSatThu(killerid);
            }
            else
            {
                 new solo_msg[128];
                 format(solo_msg, sizeof(solo_msg), "[SAT THU]{FFFFFF} Da ha mot muc tieu. Con lai %d muc tieu.", g_SoloTargetsLeft[killerid]);
                 SendClientMessage(killerid, 0xA9C4E4FF, solo_msg);
            }
        }
        else // Đối với nhiệm vụ đội
        {
            g_TeamTargetsLeft[leaderid]--;
            if(g_TeamTargetsLeft[leaderid] <= 0)
            {
                new reward;
                switch(g_MissionDifficulty[leaderid])
                {
                    case DIFFICULTY_NORMAL: reward = REWARD_NORMAL;
                    case DIFFICULTY_HARD: reward = REWARD_HARD;
                    case DIFFICULTY_SUPER_HARD: reward = REWARD_SUPER_HARD;
                }

                new global_msg[128];
                format(global_msg, sizeof(global_msg), "{00FF00}[THANH CONG] {FFFFFF}Doi sat thu cua %s da hoan thanh xuat sac nhiem vu!", GetPlayerNameExt(leaderid));
                SendGlobalMessage(global_msg, 0xFFFFFFFF);

                new team_id = g_TeamID[leaderid];
                for(new i=0; i<MAX_PLAYERS; i++)
                {
                    if(IsPlayerConnected(i) && g_TeamID[i] == team_id)
                    {
                        new success_msg[128];
                        format(success_msg, sizeof(success_msg), "[SAT THU]{FFFFFF} CHUC MUNG! Doi da hoan thanh nhiem vu. Thuong: {00FF00}$%d", reward);
                        SendClientMessage(i, 0x00FF00FF, success_msg);
                        GivePlayerCash(i, floatround(reward*1.5));
                        StartAutoWeaponDestruction(i);
                        HuyNhiemVu(i);
                        ResetSatThu(i);
                        if(CheckTangSao(i, 5)) TangTienDoHienTai(i);

                    }
                }
            }
            else
            {
                new team_msg[128];
                format(team_msg, sizeof(team_msg), "[SAT THU]{FFFFFF} Thanh vien %s da ha mot muc tieu. Con lai %d muc tieu.", GetPlayerNameExt(killerid), g_TeamTargetsLeft[leaderid]);
                InformTeam(leaderid, team_msg);
            }
        }
    }
    return 1;
}

hook OnPlayerKeyStateChange(playerid, newkeys, oldkeys)
{
    if ((newkeys & KEY_YES) && !(oldkeys & KEY_YES))
    {
        for (new i = 0; i < MAX_WEAPON_PICKUPS; i++)
        {
            if (g_WeaponPickup_Active[i] && g_WeaponPickup_OwnerID[i] == playerid && IsPlayerInRangeOfPoint(playerid, 3.0, g_WeaponPickup_X[i], g_WeaponPickup_Y[i], g_WeaponPickup_Z[i]))
            {
                ApplyAnimation(playerid, "BOMBER", "BOM_Plant", 4.1, 0, 0, 0, 0, 0, 1);
                GivePlayerValidWeapon(playerid, g_WeaponPickup_WeaponID[i], 100);
                SendClientMessage(playerid, 0x00FF00FF, "[SAT THU]{FFFFFF} Anh da nhan vu khi.");

                DisablePlayerCheckpoint(playerid);
                RemovePlayerMapIcon(playerid, 0); // Xoa icon hop vu khi
                DestroyWeaponPickup(i);

                // ========================================================================

                if(g_TeamID[playerid] != KHONG_TEAM)
                {
                    new leaderid = g_TeamLeader[playerid];
                    g_TeamWeaponPickupsLeft[leaderid]--;

                    if(g_TeamWeaponPickupsLeft[leaderid] <= 0)
                    {
                        InformTeam(leaderid, "[SAT THU]{00FF00} Toan bo doi da co vu khi. Cac muc tieu dang xuat hien tai diem tap ket...");
                        new team_id = g_TeamID[leaderid];
                        for(new member_id=0; member_id<MAX_PLAYERS; member_id++)
                        {
                            if(IsPlayerConnected(member_id) && g_TeamID[member_id] == team_id)
                            {
                                LoaiNhiemVu[member_id] = 2;
                            }
                        }
                        vitrinpc(playerid);
                    }
                    else
                    {
                        new team_msg[128];
                        format(team_msg, sizeof(team_msg), "[SAT THU]{FFFFFF} %s da nhan vu khi. Con %d nguoi chua nhan.", GetPlayerNameExt(playerid), g_TeamWeaponPickupsLeft[leaderid]);
                        InformTeam(leaderid, team_msg);
                    }
                }
                else
                {
                    LoaiNhiemVu[playerid] = 2;
                    SendClientMessage(playerid, 0xFFD700FF, "[SAT THU]{FFFFFF} Da nhan vu khi. Muc tieu dang xuat hien tai diem tap ket...");
                    vitrinpc(playerid);
                }
                break;
            }
        }
    }
    return 1;
}
//==============================================================================
//  Commands
//==============================================================================

CMD:nhanviec(playerid, params[])
{
if(PlayerInfo[playerid][pJob] != 34 && PlayerInfo[playerid][pJob2] != 34)
        {
            SCM(playerid, -1, "Ban chua nhan cong viec nay, su dung /xinviec roi moi vao viec nhe.");
            return 1;
        }
    if(NhiemVuHienTai[playerid] != 0) return SendClientMessage(playerid, 0xFF0000FF, "[SAT THU]{FFFFFF} Anh dang trong mot nhiem vu roi!");
    if(g_TeamID[playerid] != KHONG_TEAM) return SendClientMessage(playerid, 0xFF0000FF, "[SAT THU]{FFFFFF} Anh dang o trong mot doi, khong the nhan nhiem vu rieng.");

    new Float:px, Float:py, Float:pz;
    GetPlayerPos(playerid, px, py, pz);

    if(LayKhoangCach(px, py, pz, 1969.89, -1235.47, 20.04) <= 5.0)
    {
        ShowPlayerDialog(playerid, DIALOG_DIFFICULTY_CHOICE, DIALOG_STYLE_LIST, "{FFD700}[SAT THU] Chon Do Kho", "1. Thuong (Phan thuong thap)\n2. Kho (Phan thuong vua)\n3. Sieu Kho (Phan thuong cao)", "Chon", "Huy");
    }
    else
    {
        SendClientMessage(playerid, 0xFF0000FF, "[SAT THU]{FFFFFF} Anh can den gan NPC giao viec de nhan nhiem vu.");
        SetPlayerCheckpoint(playerid, 1969.89, -1235.47, 20.04, 3.0);
    }
    return 1;
}

CMD:doi(playerid, params[])
{
    new cmd[32], param[MAX_PLAYER_NAME];
    if (sscanf(params, "s[32]S", cmd, param))
    {
        SendClientMessage(playerid, 0xC0C0C0FF, "SU DUNG: /doi [lenh] [id/ten]");
        SendClientMessage(playerid, 0xC0C0C0FF, "Lenh: moi, roi, giaitan");
        return 1;
    }

    if(strcmp(cmd, "moi", true) == 0)
    {
        if(g_TeamID[playerid] == KHONG_TEAM) return SendClientMessage(playerid, 0xFF0000FF, "Anh chua o trong doi nao de moi.");
        if(g_TeamLeader[playerid] != playerid) return SendClientMessage(playerid, 0xFF0000FF, "Chi co doi truong moi co the moi thanh vien.");
        if(NhiemVuHienTai[playerid] != 0) return SendClientMessage(playerid, 0xFF0000FF, "Khong the moi khi nhiem vu cua doi dang dien ra.");

        new targetid;
        if(sscanf(param, "u", targetid)) return SendClientMessage(playerid, 0xFF0000FF, "SU DUNG: /doi moi [playerid]");

        if(!IsPlayerConnected(targetid)) return SendClientMessage(playerid, 0xFF0000FF, "ID nguoi choi khong hop le.");
        if(targetid == playerid) return SendClientMessage(playerid, 0xFF0000FF, "Anh khong the moi chinh minh.");
        if(g_TeamID[targetid] != KHONG_TEAM) return SendClientMessage(playerid, 0xFF0000FF, "Nguoi choi nay da o trong doi khac.");
        if(NhiemVuHienTai[targetid] != 0) return SendClientMessage(playerid, 0xFF0000FF, "Nguoi choi nay dang ban.");

        g_TeamInvite[targetid] = playerid;
        new inv_msg[128];
        format(inv_msg, sizeof(inv_msg), "%s (%d) da moi ban vao doi sat thu cua anh ay.", GetPlayerNameExt(playerid), playerid);
        ShowPlayerDialog(targetid, DIALOG_TEAM_INVITE, DIALOG_STYLE_MSGBOX, "{00FF00}Loi moi vao doi", inv_msg, "Dong y", "Tu choi");

        new self_msg[128];
        format(self_msg, sizeof(self_msg), "[SAT THU]{FFFFFF} Da gui loi moi den %s (%d).", GetPlayerNameExt(targetid), targetid);
        SendClientMessage(playerid, 0x00FF00FF, self_msg);
    }
    else if(strcmp(cmd, "roi", true) == 0)
    {
        if(g_TeamID[playerid] == KHONG_TEAM) return SendClientMessage(playerid, 0xFF0000FF, "Anh khong o trong doi nao.");
        if(NhiemVuHienTai[playerid] != 0) return SendClientMessage(playerid, 0xFF0000FF, "Khong the roi doi khi nhiem vu dang dien ra. Hay huy nhiem vu truoc.");
        if(g_TeamLeader[playerid] == playerid) return SendClientMessage(playerid, 0xFF0000FF, "Doi truong phai dung /doi giaitan.");

        new team_leader = g_TeamLeader[playerid];
        new team_msg[128];
        format(team_msg, sizeof(team_msg), "[SAT THU]{FFFFFF} Thanh vien %s (%d) da roi khoi doi.", GetPlayerNameExt(playerid), playerid);
        InformTeam(team_leader, team_msg);

        ResetSatThu(playerid);
        SendClientMessage(playerid, 0x00FF00FF, "Anh da roi khoi doi.");
    }
    else if(strcmp(cmd, "giaitan", true) == 0)
    {
        if(g_TeamID[playerid] == KHONG_TEAM) return SendClientMessage(playerid, 0xFF0000FF, "Anh khong co doi de giai tan.");
        if(g_TeamLeader[playerid] != playerid) return SendClientMessage(playerid, 0xFF0000FF, "Chi co doi truong moi co the giai tan doi.");
        if(NhiemVuHienTai[playerid] != 0) return SendClientMessage(playerid, 0xFF0000FF, "Khong the giai tan khi nhiem vu dang dien ra. Hay huy nhiem vu truoc.");

        new team_id = g_TeamID[playerid];
        InformTeam(playerid, "[SAT THU]{FFFFFF} Doi da duoc giai tan boi doi truong.");
        for(new i=0; i<MAX_PLAYERS; i++)
        {
            if(IsPlayerConnected(i) && g_TeamID[i] == team_id)
            {
                ResetSatThu(i);
            }
        }
    }
    return 1;
}

CMD:satthu(playerid, params[])
{
    new menu_string[256] = "{FFFFFF}1. Bat dau nhiem vu\n2. Huy bo nhiem vu";

    if (NhiemVuHienTai[playerid] == 0)
    {
        if(g_TeamID[playerid] != playerid) return SendClientMessage(playerid, 0xFF0000FF, "[SAT THU]{FFFFFF} Anh khong co nhiem vu hoac khong phai doi truong de bat dau.");
    }

    ShowPlayerDialog(playerid, DIALOG_MENU_SATTHU, DIALOG_STYLE_LIST, "{00FF00}Menu Sat thu", menu_string, "Chon", "Dong");
    return 1;
}

hook OnDialogResponse(playerid, dialogid, response, listitem, inputtext[])
{
    if(dialogid == DIALOG_DIFFICULTY_CHOICE)
    {
        if(response)
        {
            switch(listitem)
            {
                case 0: p_ChosenDifficulty[playerid] = DIFFICULTY_NORMAL;
                case 1: p_ChosenDifficulty[playerid] = DIFFICULTY_HARD;
                case 2: p_ChosenDifficulty[playerid] = DIFFICULTY_SUPER_HARD;
            }
            ShowPlayerDialog(playerid, DIALOG_NHANVIEC, DIALOG_STYLE_LIST, "{00FF00}[SAT THU] Menu Nhiem Vu", "1. Nhan nhiem vu (Don)\n2. Lap doi", "Chon", "Huy");
        }
        return 1;
    }
    else if (dialogid == DIALOG_NHANVIEC)
    {
        if (response)
        {
            switch(listitem)
            {
                case 0: // Nhiem vu don
                {
                    StartSoloMission(playerid);
                }
                case 1: // Lap doi
                {
                    g_TeamID[playerid] = playerid;
                    g_TeamLeader[playerid] = playerid;
                    g_TeamInvite[playerid] = KHONG_TEAM;
                    g_MissionDifficulty[playerid] = p_ChosenDifficulty[playerid];
                    SendClientMessage(playerid, 0x00FF00FF, "[SAT THU]{FFFFFF} Anh da tao mot doi sat thu. Dung '/doi moi [id]' de moi.");
                    SendClientMessage(playerid, 0x00FF00FF, "[SAT THU]{FFFFFF} Khi san sang, doi truong dung '/satthu' de bat dau nhiem vu.");
                }
            }
        }
        return 1;
    }
    else if(dialogid == DIALOG_TEAM_INVITE)
    {
        if(response)
        {
            new leaderid = g_TeamInvite[playerid];
            if(!IsPlayerConnected(leaderid) || g_TeamID[leaderid] == KHONG_TEAM)
            {
                SendClientMessage(playerid, 0xFF0000FF, "Loi moi khong con hieu luc.");
                return 1;
            }
            if(NhiemVuHienTai[leaderid] != 0)
            {
                SendClientMessage(playerid, 0xFF0000FF, "Khong the tham gia, doi nay da bat dau nhiem vu.");
                return 1;
            }

            g_TeamID[playerid] = g_TeamID[leaderid];
            g_TeamLeader[playerid] = leaderid;
            new join_msg[128];
            format(join_msg, sizeof(join_msg), "[SAT THU]{FFFFFF} %s (%d) da gia nhap doi.", GetPlayerNameExt(playerid), playerid);
            InformTeam(leaderid, join_msg);
            SendClientMessage(playerid, 0x00FF00FF, "Anh da gia nhap doi.");
        }
        else
        {
            new leaderid = g_TeamInvite[playerid];
            if(IsPlayerConnected(leaderid))
            {
                new decline_msg[128];
                format(decline_msg, sizeof(decline_msg), "[SAT THU]{FFFFFF} %s (%d) da tu choi loi moi.", GetPlayerNameExt(playerid), playerid);
                SendClientMessage(leaderid, 0xFF0000FF, decline_msg);
            }
        }
        g_TeamInvite[playerid] = KHONG_TEAM;
        return 1;
    }
    else if (dialogid == DIALOG_MENU_SATTHU)
    {
        if (!response) return 1;

        switch (listitem)
        {
            case 0: // Bat dau nhiem vu
            {
                if(NhiemVuHienTai[playerid] != 0) return SendClientMessage(playerid, 0xFF0000FF, "[SAT THU]{FFFFFF} Nhiem vu da bat dau roi!");
                if(g_TeamID[playerid] == KHONG_TEAM) return SendClientMessage(playerid, 0xFF0000FF, "[SAT THU]{FFFFFF} Chi co the bat dau nhiem vu doi.");
                if(g_TeamLeader[playerid] != playerid) return SendClientMessage(playerid, 0xFF0000FF, "[SAT THU]{FFFFFF} Chi doi truong moi co the bat dau.");

                new team_id = g_TeamID[playerid];
                new team_members_count = 0;
                for(new i=0; i<MAX_PLAYERS; i++)
                {
                    if(IsPlayerConnected(i) && g_TeamID[i] == team_id) team_members_count++;
                }

                if(team_members_count < 2) return SendClientMessage(playerid, 0xFF0000FF, "[SAT THU]{FFFFFF} Doi phai co it nhat 2 thanh vien.");

                StartTeamMission(playerid);
            }
            case 1: // Huy bo nhiem vu
            {
                if (NhiemVuHienTai[playerid] != 1) return SendClientMessage(playerid, 0xFF0000FF, "[SAT THU]{FFFFFF} Anh khong co nhiem vu nao de huy.");

                new global_msg[128];
                if(g_TeamID[playerid] != KHONG_TEAM)
                {
                    if(g_TeamLeader[playerid] != playerid) return SendClientMessage(playerid, 0xFF0000FF, "[SAT THU]{FFFFFF} Chi doi truong moi duoc huy nhiem vu doi.");

                    new team_id = g_TeamID[playerid];
                    format(global_msg, sizeof(global_msg), "{FFA500}[HUY BO] {FFFFFF}Doi sat thu cua %s da huy nhiem vu.", GetPlayerNameExt(playerid));
                    SendGlobalMessage(global_msg, 0xFFFFFFFF);

                    for(new i=0; i<MAX_PLAYERS; i++)
                    {
                        if(IsPlayerConnected(i) && g_TeamID[i] == team_id)
                        {
                            HuyNhiemVu(i);
                            ResetSatThu(i);
                            SendClientMessage(i, 0xFF0000FF, "[SAT THU]{FFFFFF} Nhiem vu da bi huy bo boi doi truong!");
                        }
                    }
                }
                else
                {
                    format(global_msg, sizeof(global_msg), "{FFA500}[HUY BO] {FFFFFF}Sat thu %s da huy nhiem vu.", GetPlayerNameExt(playerid));
                    SendGlobalMessage(global_msg, 0xFFFFFFFF);
                    HuyNhiemVu(playerid);
                    ResetSatThu(playerid);
                    SendClientMessage(playerid, 0xFF0000FF, "[SAT THU]{FFFFFF} Nhiem vu da bi huy bo!");
                }
            }
        }
    }
    return 1;
}

//==============================================================================
//  CAC HAM TU DONG HOA
//==============================================================================
public StartSoloMission(playerid)
{
    g_MissionDifficulty[playerid] = p_ChosenDifficulty[playerid];
    NhiemVuHienTai[playerid] = 1;
    LoaiNhiemVu[playerid] = 1;
    SoLanCanhBao[playerid] = 0;

    new global_msg[128];
    format(global_msg, sizeof(global_msg), "{FFFF00}[BAT DAU] {FFFFFF}Sat thu %s da nhan mot nhiem vu don!", GetPlayerNameExt(playerid));
    SendGlobalMessage(global_msg, 0xFFFFFFFF);

    new rand_idx = random(sizeof(ViTriNgauNhien));
    new Float:x=ViTriNgauNhien[rand_idx][0], Float:y=ViTriNgauNhien[rand_idx][1], Float:z=ViTriNgauNhien[rand_idx][2];
    new vukhi_id = SATTHU_VUKHI_1 + random(4);

    CreateWeaponPickup(playerid, x, y, z, vukhi_id);
    SetPlayerCheckpoint(playerid, x, y, z, 4.0);
    SetPlayerMapIcon(playerid, 0, x, y, z, 6, 0x00FF00FF, MAPICON_LOCAL); // Icon hop vu khi (ID 0)
    SendClientMessage(playerid, 0x00FF00FF, "[SAT THU]{FFFFFF} Anh da nhan nhiem vu. Di den diem xanh la de nhan vu khi (phim Y).");
}

public StartTeamMission(leaderid)
{
    new team_id = g_TeamID[leaderid];
    new team_members_count = 0;

    new global_msg[128];
    format(global_msg, sizeof(global_msg), "{FFFF00}[BAT DAU] {FFFFFF}Doi sat thu do %s dan dau da bat dau nhiem vu!", GetPlayerNameExt(leaderid));
    SendGlobalMessage(global_msg, 0xFFFFFFFF);

    InformTeam(leaderid, "[SAT THU]{00FF00} Nhiem vu bat dau! Cac vi tri nhan vu khi da duoc chi dinh.");

    for(new member_id=0; member_id<MAX_PLAYERS; member_id++)
    {
        if(IsPlayerConnected(member_id) && g_TeamID[member_id] == team_id)
        {
            NhiemVuHienTai[member_id] = 1;
            LoaiNhiemVu[member_id] = 1;
            SoLanCanhBao[member_id] = 0;
            g_MissionDifficulty[member_id] = g_MissionDifficulty[leaderid];

            new rand_idx = random(sizeof(ViTriNgauNhien));
            new Float:x=ViTriNgauNhien[rand_idx][0], Float:y=ViTriNgauNhien[rand_idx][1], Float:z=ViTriNgauNhien[rand_idx][2];
            new vukhi_id = SATTHU_VUKHI_1 + random(4);

            CreateWeaponPickup(member_id, x, y, z, vukhi_id);
            SetPlayerCheckpoint(member_id, x, y, z, 4.0);
            SetPlayerMapIcon(member_id, 0, x, y, z, 6, 0x00FF00FF, MAPICON_LOCAL); // Icon hop vu khi (ID 0)
            team_members_count++;
        }
    }
    g_TeamWeaponPickupsLeft[leaderid] = team_members_count;
}

public SpawnMissionTargets(leader_or_playerid)
{
    new is_solo = (g_TeamID[leader_or_playerid] == KHONG_TEAM);
    new leaderid = is_solo ? leader_or_playerid : g_TeamLeader[leader_or_playerid];

    if (!IsPlayerConnected(leaderid)) return;

    // Lay vi tri tap ket de spawn NPC xung quanh.
    // Neu la team, se lay vi tri cua doi truong lam trung tam.

    new Float:centerX = g_MissionCheckpoint[leaderid][0];
    new Float:centerY = g_MissionCheckpoint[leaderid][1];
    new Float:centerZ = g_MissionCheckpoint[leaderid][2];

    GetPlayerPos(leader_or_playerid, centerX, centerY, centerZ);

    new num_members = 1;
    if(!is_solo)
    {
        num_members = 0;
        new team_id = g_TeamID[leaderid];
        for(new i=0; i<MAX_PLAYERS; i++) if(IsPlayerConnected(i) && g_TeamID[i] == team_id) num_members++;
    }

    new num_npcs = 0;
    switch(g_MissionDifficulty[leaderid])
    {
        case DIFFICULTY_NORMAL: num_npcs = (random(2) + 1) * num_members;
        case DIFFICULTY_HARD:   num_npcs = (random(2) + 2) * num_members;
        case DIFFICULTY_SUPER_HARD: num_npcs = 3 * num_members;
    }

    if(is_solo)
    {
        if(num_npcs > MAX_SOLO_TARGETS) num_npcs = MAX_SOLO_TARGETS;
        g_SoloTargetsLeft[leaderid] = num_npcs;
        SendClientMessage(leaderid, 0xFF0000FF, "[SAT THU]{FFFFFF} Cac muc tieu da xuat hien tren ban do. Tieu diet toan bo!");
    }
    else
    {
        if(num_npcs > MAX_TEAM_TARGETS) num_npcs = MAX_TEAM_TARGETS;
        g_TeamTargetsLeft[leaderid] = num_npcs;
        InformTeam(leaderid, "[SAT THU]{FFFFFF} Cac muc tieu da xuat hien. Hay kiem tra ban do va tieu diet toan bo!");
    }

    for(new i=0; i < num_npcs; i++)
    {
        new npc_name[48];
        format(npc_name, sizeof(npc_name), "MucTieu_%s_%d", GetPlayerNameExt(leaderid), i);

        // Spawn NPC tai vi tri ngau nhien xung quanh diem tap ket
        new Float:x = centerX + (float(random(20)) - 10.0);
        new Float:y = centerY + (float(random(20)) - 10.0);
        new Float:z = centerZ;

        new npcid = FCNPC_Create(npc_name);
        if(FCNPC_IsValid(npcid))
        {
            FCNPC_Spawn(npcid, 20 + random(280), x, y, z);
            FCNPC_SetWeapon(npcid, SATTHU_VUKHI_1 + random(4));
            FCNPC_SetAmmo(npcid, 9999);
            FCNPC_SetHealth(npcid, 100.0);
            FCNPC_SetArmour(npcid, 0.0);

            switch(g_MissionDifficulty[leaderid])
            {
                case DIFFICULTY_HARD: FCNPC_SetHealth(npcid, 150.0);
                case DIFFICULTY_SUPER_HARD:
                {
                    FCNPC_SetHealth(npcid, 200.0);
                    FCNPC_SetArmour(npcid, 100.0);
                }
            }

            if(is_solo)
            {
                g_SoloTargetNPCs[leaderid][i] = npcid;
                SetPlayerMapIcon(leaderid, i + 2, x, y, z, 23, 0xFF0000FF, MAPICON_LOCAL); // ID icon muc tieu bat dau tu 2
                FCNPC_ShowInTabListForPlayer(npcid, leaderid);
            }
            else
            {
                g_TeamTargetNPCs[leaderid][i] = npcid;
                new team_id = g_TeamID[leaderid];
                for(new member_id=0; member_id<MAX_PLAYERS; member_id++)
                {
                    if(IsPlayerConnected(member_id) && g_TeamID[member_id] == team_id)
                    {
                        SetPlayerMapIcon(member_id, i + 2, x, y, z, 23, 0xFF0000FF, MAPICON_LOCAL); // ID icon muc tieu bat dau tu 2
                        FCNPC_ShowInTabListForPlayer(npcid, member_id);
                    }
                }
            }
        }
    }
}
//==============================================================================
//  HE THONG TIEU HUY VU KHI HEN GIO (Phuc hoi & Tu dong hoa)
//==============================================================================
stock StartAutoWeaponDestruction(playerid)
{
    for (new i = 0; i < MAX_DESTRUCTION_SITES; i++)
    {
        if (!g_Destruction_Active[i])
        {
            new Float:x, Float:y, Float:z;
            GetPlayerPos(playerid, x, y, z);

            ResetPlayerWeapons(playerid);
            ApplyAnimation(playerid, "BOMBER", "BOM_Plant", 4.1, 0, 0, 0, 0, 0, 1);

            g_Destruction_Object[i] = CreateDynamicObject(WEAPON_PICKUP_MODEL, x, y, z - 0.7, 0.0, 0.0, float(random(360)));
            g_Destruction_Text[i] = CreateDynamic3DTextLabel("", 0xFF0000FF, x, y, z + 0.1, 20.0, INVALID_PLAYER_ID, INVALID_VEHICLE_ID, 1);
            g_Destruction_Active[i] = true;
            g_Destruction_X[i] = x;
            g_Destruction_Y[i] = y;
            g_Destruction_Z[i] = z;
            g_Destruction_TimeLeft[i] = 15;

            UpdateDestructionText(i);
            g_Destruction_Timer[i] = SetTimerEx("UpdateDestructionTimer", 1000, false, "i", i);
            SendClientMessage(playerid, 0x00FF00FF, "[SAT THU]{FFFFFF} Vu khi nhiem vu da duoc vut bo. No se tu huy sau 15 giay.");
            return i;
        }
    }
    ResetPlayerWeapons(playerid);
    SendClientMessage(playerid, 0xFF0000FF, "[SAT THU]{FFFFFF} He thong tieu huy dang ban. Vu khi cua ban da duoc thu hoi an toan.");
    return -1;
}

public UpdateDestructionTimer(index)
{
    if (!g_Destruction_Active[index]) return 0;
    g_Destruction_TimeLeft[index]--;
    if (g_Destruction_TimeLeft[index] <= 0)
    {
        DestroyWeaponDestruction(index);
    }
    else
    {
        UpdateDestructionText(index);
        g_Destruction_Timer[index] = SetTimerEx("UpdateDestructionTimer", 1000, false, "i", index);
    }
    return 1;
}

stock UpdateDestructionText(index)
{
    if (!g_Destruction_Active[index]) return;
    new str[128];
    format(str, sizeof(str), "{FF0000}Dang tieu huy vu khi\nCon lai: {FFFFFF}%d giay...", g_Destruction_TimeLeft[index]);
    UpdateDynamic3DTextLabelText(g_Destruction_Text[index], 0xFFFFFFFF, str);
}

stock DestroyWeaponDestruction(index)
{
    if (g_Destruction_Active[index])
    {
        CreateExplosion(g_Destruction_X[index], g_Destruction_Y[index], g_Destruction_Z[index], 12, 10.0);
        if(IsValidDynamicObject(g_Destruction_Object[index])) DestroyDynamicObject(g_Destruction_Object[index]);
        if(IsValidDynamic3DTextLabel(g_Destruction_Text[index])) DestroyDynamic3DTextLabel(g_Destruction_Text[index]);
        if(g_Destruction_Timer[index]) KillTimer(g_Destruction_Timer[index]);
        g_Destruction_Active[index] = false;
    }
}

//==============================================================================
//  Cac ham ho tro & He thong
//==============================================================================

stock CreateWeaponPickup(playerid, Float:x, Float:y, Float:z, weaponid)
{
    for (new i = 0; i < MAX_WEAPON_PICKUPS; i++)
    {
        if (!g_WeaponPickup_Active[i])
        {
            g_WeaponPickup_Object[i] = CreateDynamicObject(WEAPON_PICKUP_MODEL, x, y, z - 0.7, 0.0, 0.0, float(random(360)));
            g_WeaponPickup_Text[i] = CreateDynamic3DTextLabel("", 0xFFFFFFFF, x, y, z + 0.3, 20.0, INVALID_PLAYER_ID, INVALID_VEHICLE_ID, 1);
            g_WeaponPickup_Active[i] = true;
            g_WeaponPickup_X[i] = x;
            g_WeaponPickup_Y[i] = y;
            g_WeaponPickup_Z[i] = z;
            g_WeaponPickup_OwnerID[i] = playerid;
            g_WeaponPickup_WeaponID[i] = weaponid;
            g_WeaponPickup_TimeLeft[i] = 300;
            UpdateWeaponPickupText(i);
            g_WeaponPickup_Timer[i] = SetTimerEx("UpdateWeaponPickupTimer", 1000, false, "i", i);
            return i;
        }
    }
    return -1;
}

public UpdateWeaponPickupTimer(index)
{
    if (!g_WeaponPickup_Active[index]) return 0;
    g_WeaponPickup_TimeLeft[index]--;
    if (g_WeaponPickup_TimeLeft[index] <= 0)
    {
        DestroyWeaponPickup(index);
    }
    else
    {
        UpdateWeaponPickupText(index);
        g_WeaponPickup_Timer[index] = SetTimerEx("UpdateWeaponPickupTimer", 1000, false, "i", index);
    }
    return 1;
}

stock UpdateWeaponPickupText(index)
{
    if (!g_WeaponPickup_Active[index] || !IsPlayerConnected(g_WeaponPickup_OwnerID[index]))
    {
        DestroyWeaponPickup(index);
        return;
    }
    new tenst[MAX_PLAYER_NAME];
    GetPlayerName(g_WeaponPickup_OwnerID[index], tenst, sizeof(tenst));

    new str[256];
    new minutes = g_WeaponPickup_TimeLeft[index] / 60;
    new seconds = g_WeaponPickup_TimeLeft[index] % 60;

    format(str, sizeof(str), "{FFFF00}Hop vu khi\n{FFFFFF}Cua Sat thu: %s\n{00FF00}Thoi han: %d phut %d giay\n{FFFFFF}Nhan {FF0000}Y{FFFFFF} de lay vu khi", tenst, minutes, seconds);
    UpdateDynamic3DTextLabelText(g_WeaponPickup_Text[index], 0xFFFFFFFF, str);
}

stock DestroyWeaponPickup(index)
{
    if (g_WeaponPickup_Active[index])
    {
        if(IsValidDynamicObject(g_WeaponPickup_Object[index])) DestroyDynamicObject(g_WeaponPickup_Object[index]);
        if(IsValidDynamic3DTextLabel(g_WeaponPickup_Text[index])) DestroyDynamic3DTextLabel(g_WeaponPickup_Text[index]);
        if(g_WeaponPickup_Timer[index]) KillTimer(g_WeaponPickup_Timer[index]);
        g_WeaponPickup_Active[index] = false;
    }
}

stock HuyNhiemVu(playerid)
{
    if(g_TeamID[playerid] != KHONG_TEAM)
    {
        new leaderid = g_TeamLeader[playerid];
        if(IsPlayerConnected(leaderid))
        {
            for(new i=0; i<MAX_TEAM_TARGETS; i++)
            {
                new npcid = g_TeamTargetNPCs[leaderid][i];
                if(npcid != 0)
                {
                    //FCNPC_Destroy(npcid);
                }
                g_TeamTargetNPCs[leaderid][i] = 0;
            }
        }
    }
    else
    {
        for(new i=0; i<MAX_SOLO_TARGETS; i++)
        {
            new npcid = g_SoloTargetNPCs[playerid][i];
            if(npcid != 0)
            {
                //FCNPC_Destroy(npcid);
            }
            g_SoloTargetNPCs[playerid][i] = 0;
        }
    }

    NhiemVuHienTai[playerid] = 0;
    SoLanCanhBao[playerid] = 0;
    LoaiNhiemVu[playerid] = 0;

    for (new i = 0; i < MAX_WEAPON_PICKUPS; i++)
    {
        if (g_WeaponPickup_Active[i] && g_WeaponPickup_OwnerID[i] == playerid)
        {
            DestroyWeaponPickup(i);
            break;
        }
    }
    DisablePlayerCheckpoint(playerid);
    for(new i = 0; i < MAX_TEAM_TARGETS + 2; i++) // Xoa het cac icon co the co
    {
        RemovePlayerMapIcon(playerid, i);
    }
}

stock Float:LayKhoangCach(Float:x1, Float:y1, Float:z1, Float:x2, Float:y2, Float:z2)
{
    new Float:dx = x1 - x2, Float:dy = y1 - y2, Float:dz = z1 - z2;
    return floatsqroot(dx*dx + dy*dy + dz*dz);
}

stock ResetSatThu(playerid)
{
    HuyNhiemVu(playerid);

    new leaderid = g_TeamLeader[playerid];
    if(g_TeamID[playerid] != KHONG_TEAM && IsPlayerConnected(leaderid))
    {
        g_TeamTargetsLeft[leaderid] = 0;
        g_TeamWeaponPickupsLeft[leaderid] = 0;
        for(new i=0; i<MAX_TEAM_TARGETS; i++) g_TeamTargetNPCs[leaderid][i] = 0;
    }

    g_TeamID[playerid] = KHONG_TEAM;
    g_TeamLeader[playerid] = KHONG_TEAM;
    g_TeamInvite[playerid] = KHONG_TEAM;

    for(new i=0; i<MAX_SOLO_TARGETS; i++) g_SoloTargetNPCs[playerid][i] = 0;
    g_SoloTargetsLeft[playerid] = 0;
    p_ChosenDifficulty[playerid] = DIFFICULTY_NORMAL;
}

stock InformTeam(leaderid, const message[])
{
    if(!IsPlayerConnected(leaderid)) return;
    new team_id = g_TeamID[leaderid];
    if(team_id == KHONG_TEAM)
    {
        SendClientMessage(leaderid, 0xA9C4E4FF, message);
        return;
    }

    for(new i=0; i<MAX_PLAYERS; i++)
    {
        if(IsPlayerConnected(i) && g_TeamID[i] == team_id)
        {
            SendClientMessage(i, 0xA9C4E4FF, message);
        }
    }
}

stock SendGlobalMessage(const message[], color)
{
    for(new i = 0; i < MAX_PLAYERS; i++)
    {
        if(IsPlayerConnected(i))
        {
            SendClientMessage(i, color, message);
        }
    }
}

stock vitrinpc(playerid)
{
    // ========================================================================
                // [GEMINI] THAY DOI: DAT CHECKPOINT MOI CHO NGUOI CHOI, KHONG DICH CHUYEN
                // ========================================================================
                new rand_idx = random(sizeof(ViTriNgauNhien));
                new Float:newX = ViTriNgauNhien[rand_idx][0];
                new Float:newY = ViTriNgauNhien[rand_idx][1];
                new Float:newZ = ViTriNgauNhien[rand_idx][2];

                // Luu vi tri moi nay de NPC co the spawn tai do
                g_MissionCheckpoint[playerid][0] = newX;
                g_MissionCheckpoint[playerid][1] = newY;
                g_MissionCheckpoint[playerid][2] = newZ;

                SetPlayerCheckpoint(playerid, newX, newY, newZ, 5.0);
                CP[playerid] = 3030;
                SetPlayerMapIcon(playerid, 1, newX, newY, newZ, 2, 0xFF0000FF, MAPICON_LOCAL); // Dat icon moi (ID 1) cho diem tap ket
                SendClientMessage(playerid, 0xFFFF00AA, "[SAT THU] {FFFFFF}Diem tap ket moi da duoc danh dau (mau do). Hay den do de tieu diet muc tieu!");
                return 1;
}
