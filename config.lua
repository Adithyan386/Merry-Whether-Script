Config = {}

Config.Framework = 'auto'
Config.Target = 'ox'
Config.Inventory = 'ox_inventory'
Config.Ambulance = 'auto'
Config.ResetTestCooldownsOnRestart = false -- Only applies while LocalTest is true
Config.LocalTest = false -- Public server defaults use the configured medical provider.

Config.HeistLocation = vector3(
    566.0871, -3121.4592, 18.7686
)

Config.NPCSpawnLocation = vector3(
    578.3870, -3119.9626, 6.0693
)

Config.RespawnLocation = vector4(
    232.9252, -782.2129, 30.3114, 356.7282
)

Config.InteractionDistance = 2.0
Config.HeistRadius = 150.0
Config.RequiredPolice = 0

Config.SoloDuration = 600 -- seconds
Config.TeamDuration = 900 -- seconds
Config.PreparationTime = 10
Config.GlobalCooldown = 7200
Config.PersonalCooldown = Config.GlobalCooldown -- one duration for all participants

Config.WaveCount = 5
Config.NPCPerWave = 20
Config.TimeBetweenWaves = 30

Config.MinTeamPlayers = 2
Config.MaxTeamPlayers = 4
Config.InviteDistance = 5.0
Config.InviteTimeout = 30

Config.SoloReward = 100000
Config.TeamReward = 400000
Config.TeamRewardPerPlayer = false -- false splits the pool, true pays the full amount to each eligible member
Config.MoneyType = 'black_money'

Config.Debug = false

Config.Team = {
    MinPlayers = Config.MinTeamPlayers,
    MaxPlayers = Config.MaxTeamPlayers,
    InviteDistance = Config.InviteDistance,
    InviteTimeout = Config.InviteTimeout,
    LobbyTimeout = 180,
    RequireReady = true,
    AllowLateJoining = false
}

Config.Timer = {
    Enabled = true,
    SoloDuration = Config.SoloDuration,
    TeamDuration = Config.TeamDuration,
    Position = 'top-center',
    ParticipantsOnly = true,
    ShowWave = true,
    ShowRemainingNPC = true,
    ShowTeamAlive = true,
    ShowProgressBar = true,
    WarningTime = 300,
    CriticalTime = 60,
    PlayWarningSound = true,
    HideOnDeath = true,
    HideOnComplete = true,
    HideOnFailure = true
}

Config.Waves = {
    TotalWaves = Config.WaveCount,
    NPCPerWave = Config.NPCPerWave,
    ReinforcementDelay = Config.TimeBetweenWaves,
    RequireAllNPCDead = true,
    DynamicDifficulty = true,
    RemoveDeadNPCs = true,
    DeadNPCRemovalDelay = 15
}

Config.Difficulty = {
    [1] = {
        Label = 'Medium - Hard',
        Health = 100,
        Armour = 200,
        Accuracy = 100,
        CombatAbility = 1
    },

    [2] = {
        Label = 'Hard',
        Health = 100,
        Armour = 200,
        Accuracy = 100,
        CombatAbility = 2
    },

    [3] = {
        Label = 'Very Hard',
        Health = 100,
        Armour = 200,
        Accuracy = 100,
        CombatAbility = 2
    },

    [4] = {
        Label = 'Extreme',
        Health = 100,
        Armour = 200,
        Accuracy = 100,
        CombatAbility = 2
    }
}

Config.NPCModels = {
    's_m_y_blackops_01',
    's_m_y_blackops_02',
    's_m_y_blackops_03',
    's_m_y_marine_01'
}

Config.NPCWeapons = {
    'WEAPON_ASSAULTRIFLE',
    'WEAPON_CARBINERIFLE',
    'WEAPON_PUMPSHOTGUN',
    'WEAPON_SMG',
    'WEAPON_COMBATPISTOL'
}

Config.KillEffects = {
    Enabled = true,
    HeadshotEnabled = true,
    BodyshotEnabled = true,
    SoundEnabled = true,
    Duration = 1800,
    ShowKillCounter = true,
    ShowKillStreak = true,
    Position = 'bottom-center'
}

Config.DeathSystem = {
    Enabled = true,
    AutoRevive = true,
    ReviveDelay = 5000,

    RespawnLocation = Config.RespawnLocation,

    Health = 200,
    Armour = 0,
    AllowRejoin = false,
    LeaderDeathFailsHeist = true
}

Config.Failure = {
    LeaderDeath = true,
    LeaderDisconnect = true,
    TimerExpired = true,
    LeaveArea = true,
    LeaveAreaGracePeriod = 30,
    AllPlayersDead = true
}

Config.Rewards = {
    MoneyType = Config.MoneyType,
    SoloReward = Config.SoloReward,
    TeamReward = Config.TeamReward,
    SplitEqually = true,
    TeamRewardPerPlayer = Config.TeamRewardPerPlayer,
    RewardEliminatedPlayers = true,
    RewardDisconnectedPlayers = false,
    RewardOnFailure = false
}

Config.Cooldowns = {
    Global = {
        Enabled = true,
        Duration = Config.GlobalCooldown,
        ApplyOnSuccess = true,
        ApplyOnFailure = true,
        SaveToDatabase = true
    },

    Personal = {
        Enabled = true,
        Duration = Config.PersonalCooldown,
        ApplyOnSuccess = true,
        ApplyOnFailure = true,
        ApplyToLeader = true,
        ApplyToMembers = true,
        BlockInvitations = true,
        BlockJoining = true,
        BlockSolo = true,
        BlockTeamCreation = true
    }
}

Config.Cleanup = {
    Enabled = true,
    RemoveDeadNPCs = true,
    DeadNPCDelay = 15,
    RemoveAliveNPCsOnEnd = true,
    RemoveAllCorpsesOnEnd = true,
    RemoveDroppedWeapons = true,
    RemoveBlips = true,
    RemoveProps = true,
    CleanupOnSuccess = true,
    CleanupOnFailure = true,
    CleanupOnResourceStop = true,
    VerifyDeletion = true
}

Config.Bucket = 935712 -- reserve exclusively
Config.AccountWide = false
Config.CooldownOnInterrupt = true
Config.BlackItem = 'black_money'
Config.Blip = {Enabled=false, Sprite=630, Colour=5, Scale=0.8}
-- Search areas, not fixed spawn points. Entries can have ordered route waypoints.
local start,ground=Config.HeistLocation,Config.NPCSpawnLocation
Config.Entries = {
 {Name='East', Center=ground, Route={}},
 {Name='North', Center=vector3(start.x,start.y+19.0,ground.z), Route={}},
 {Name='West', Center=vector3(start.x-19.0,start.y,ground.z), Route={}},
 {Name='South', Center=vector3(start.x,start.y-19.0,ground.z), Route={}},
 {Name='Outer West', Center=vector3(536.8777,-3120.4290,6.0698), Heading=11.0071, Radius=6.0, Route={}},
 {Name='Upper West', Center=vector3(521.9241,-3119.3323,18.7090), Heading=270.6625, Radius=5.0, Route={}},
 {Name='Upper SW', Center=vector3(547.5061,-3141.0649,17.2155), Heading=350.1854, Radius=5.0, Route={}},
 {Name='Upper Central', Center=vector3(568.2784,-3131.0317,17.3656), Heading=269.9343, Radius=5.0, Route={}},
 {Name='Upper SE', Center=vector3(591.1279,-3136.5281,17.2152), Heading=359.7453, Radius=5.0, Route={}}
}
Config.Spawn = {Radius=12, Spacing=2.25, SafeDistance=6, MaxZ=1.8, Retries=5}
-- Indices of the two upper approaches. Only use checked exits as waypoints.
Config.Approaches = {7,9}
Config.Scale = {Health=0, MaxHealth=100, Armour=0, MaxArmour=200, Accuracy=0, MaxAccuracy=100}
Config.StreakSeconds = 8
Config.UI = {Title='Merryweather Heist', Description='Hold the docks. Defeat every wave and keep your leader alive.', ScoreSeconds=25, Vitals=true, Gold='#FFC107', Scale=1}
Config.Label = 'Start Merryweather Heist'
Config.Spawn.Clearance=0.55
Config.Spawn.ExitLength=3.5
Config.Spawn.ProbeGraceMs=6000 -- additional scan time if needed
Config.Spawn.LocalReserve=false -- avoid unchecked positions even in local tests
Config.Spawn.BlockedMs=12000
Config.Spawn.RelocateDistance=12
Config.Spawn.RegisterTimeoutMs = 1000
Config.Spawn.DeployTimeoutMs = 7000

-- Guards first rush the interaction point, then pursue live participants.
Config.Assault = {
    Start = Config.HeistLocation,
    Route = {}, -- optional ordered vector3 points for stairs or a custom interior
    ArrivalRadius = 4.0,
    CloseRange = 9.0,
    RunSpeed = 3.0,
    FireRate = 850,
    AccuracyBonus = 0,
    RetaskMs = 5500,
    StalledMs = 3500,
    UpdateMs = 350
}
Config.Spawn.RepairDelayMs = 1500
Config.Spawn.MissingGraceMs = 1500

Config.Spawn.FirstGuardTimeoutMs = 30000 -- initial deployment only
