-- LX scripts Merry whether V2
-- Edit this file for gameplay, UI and server options. Units are seconds unless marked Ms.
-- This file is shared with players. Keep secrets in server.cfg.
Config = {}

-- 1. Identity, interface and interaction
Config.Name = 'LX scripts Merry whether V2'
Config.UI = {
    Title = Config.Name,
    Description = 'Hold the docks. Defeat every wave and keep your leader alive.',
    Section = 'Operations',
    ScoreSeconds = 25,
    Vitals = true,
    Gold = '#FFC107',
    WarningColor = '#f97316',
    CriticalColor = '#ef4444',
    FinalColor = '#ff3030',
    HeadshotColor = '#ff3939',
    Scale = 1,
    SoundVolume = 0.46, -- 0 to 1
    TickMs = 150,
    Currency = '$',
    StartSolo = 'Start Solo',
    CreateTeam = 'Create Team',
    StartRobbery = 'Start robbery',
    Invite = 'Invite closest player',
    Success = 'MISSION SUCCESSFUL',
    Failed = 'MISSION FAILED'
}
Config.Label = 'Start ' .. Config.Name
Config.Interaction = { OxIcon='fa-solid fa-shield-halved', QBIcon='fas fa-shield-alt' }
Config.Commands = {
    Leave='mwleave', Cancel='mwcancel', Resolve='mwresolve',
    Doctor='mwdoctor', Retry='mwretry', ResetTest='mwresettest'
}

-- 2. Framework and testing

Config.Framework = 'auto'
Config.Target = 'ox'
Config.Inventory = 'ox_inventory'
Config.Ambulance = 'auto'
Config.ResetTestCooldownsOnRestart = false -- Only applies while LocalTest is true
Config.LocalTest = false -- Public server defaults use the configured medical provider.

-- 3. Locations, access, mission length and payouts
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
Config.RequiredPolice = 0 -- 0 disables the check
Config.PoliceJobs = { police=true }
Config.PoliceOnDutyOnly = true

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

-- 4. Squad, HUD, waves and guard stats by player count
Config.Team = {
    MinPlayers = Config.MinTeamPlayers,
    MaxPlayers = Config.MaxTeamPlayers,
    InviteDistance = Config.InviteDistance,
    InviteTimeout = Config.InviteTimeout,
    LobbyTimeout = 180,
    RequireReady = true,
}

Config.Timer = {
    Enabled = true,
    SoloDuration = Config.SoloDuration,
    TeamDuration = Config.TeamDuration,
    Position = 'top-center',
    ShowWave = true,
    ShowRemainingNPC = true,
    ShowTeamAlive = true,
    ShowProgressBar = true,
    WarningTime = 300,
    CriticalTime = 60,
    FinalSeconds = 10,
    PlayWarningSound = true,
}

Config.Waves = {
    TotalWaves = Config.WaveCount,
    NPCPerWave = Config.NPCPerWave,
    ReinforcementDelay = Config.TimeBetweenWaves,
    DynamicDifficulty = true,
    RemoveDeadNPCs = true,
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

-- 5. Revival, failure, payments and cooldowns
Config.DeathSystem = {
    Enabled = true,
    AutoRevive = true,
    ReviveDelay = 5000,

    RespawnLocation = Config.RespawnLocation,

    Health = 200,
    Armour = 0,
}

Config.Failure = {
    LeaveArea = true,
    LeaveAreaGracePeriod = 30,
}

Config.Rewards = {
    MoneyType = Config.MoneyType,
    SoloReward = Config.SoloReward,
    TeamReward = Config.TeamReward,
    TeamRewardPerPlayer = Config.TeamRewardPerPlayer,
    RewardEliminatedPlayers = true,
}

Config.Cooldowns = {
    Global = {
        Enabled = true,
        Duration = Config.GlobalCooldown,
        ApplyOnSuccess = true,
        ApplyOnFailure = true,
    },

    Personal = {
        Enabled = true,
        Duration = Config.PersonalCooldown,
        ApplyOnSuccess = true,
        ApplyOnFailure = true,
        ApplyToLeader = true,
        ApplyToMembers = true,
    }
}

Config.Cleanup = { DeadNPCDelay=15 } -- seconds before removing fallen guards

-- 6. Instance, map and spawn safety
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
-- Additional points per wave and upper bounds
Config.Scale = {Health=0, MaxHealth=100, Armour=0, MaxArmour=200, Accuracy=0, MaxAccuracy=100}
Config.StreakSeconds = 8
Config.KillCreditMs = 1800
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
    UpdateMs = 350,
    ScanMs = 2500,
    TargetWeight = 0.65,
    WaypointRadius = 2.5,
    FiringPattern = 'FIRING_PATTERN_BURST_FIRE',
    VisionMultiplier = 1.5,
    CombatRange = 1,
    CombatMovement = 3,
    InfiniteAmmo = true,
    Ammo = 999
}
Config.Spawn.RepairDelayMs = 1500
Config.Spawn.MissingGraceMs = 1500

Config.Spawn.FirstGuardTimeoutMs = 30000 -- initial deployment only

Config.Spawn.MoveThreshold = 1.2
Config.Spawn.ReportMs = 3500
Config.Spawn.RecentHitMs = 5000
Config.Spawn.MaxRepairDelayMs = 8000
Config.Spawn.RecheckBeforeWaveMs = 12000
Config.Spawn.ProbeRadius = 0.42
Config.Spawn.LedgeTolerance = 0.4

-- 7. Performance and integrations
Config.Performance = { ActiveMs=100, IdleMs=500, HudSyncMs=1000, DeathCheckMs=250 }
Config.CreateMissingTables = true
Config.Logs = {
    Enabled = true, -- also requires a private server.cfg setting
    Convar = 'lx_merryweather_webhook',
    QueueLimit = 200, RetryLimit = 5, DelayMs = 600,
    Events = {
        RobberyStarted=true, RobberyCompleted=true, RobberyFailed=true,
        PlayerEliminated=true, RewardLogs=true, SuspiciousActivity=true, AdminLogs=true
    }
}

-- 8. Notifications. Preserve the %s and %d formatting placeholders.
Config.Messages={
 police='Requires %d eligible police officers.',
 checking='Checking entry routes', waiting='Waiting for clear ground near the docks.',
 busy='Merryweather security is on high alert.', denied='Check your location, health, restraints, team and cooldown.',
 offline='Heist unavailable. Check dependencies and database.', noone='No eligible player within range.',
 expired='Invitation expired or unavailable.', ready='All members must be ready and near the leader.',
 failed='ROBBERY FAILED', leader='Your team leader has been eliminated.', drop='Team leader disconnected.',
 abandon='Leader abandoned the robbery.', time='The robbery timer expired.',
 wave='WAVE %02d/%02d', incoming='%d Merryweather soldiers incoming!', final='FINAL WAVE',
 finish='Eliminate the remaining security forces!', clear='WAVE CLEARED', wait='Reinforcements arriving in %d seconds!',
 member='TEAM MEMBER ELIMINATED', out='%s has been eliminated. Continue the mission.',
 warning='5 MINUTES REMAINING', hurry='Complete the robbery before time runs out!',
 critical='FINAL MINUTE', last='Eliminate the remaining enemies!', returnNow='Return to the heist area',
 spawn='Unable to deploy security forces safely.', medical='Medical recovery failed. Contact EMS.',
 closed='Team lobby closed.', left='Member disconnected', unavailable='ROBBERY UNAVAILABLE'
}
