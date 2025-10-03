
using { /Fortnite.com/Devices }
using { /Verse.org/Simulation }
using { /UnrealEngine.com/Temporary/Diagnostics }
using { /Fortnite.com/FortPlayerUtilities }
using { /Fortnite.com/Playspaces }
using { /Fortnite.com/Characters }
using { /Fortnite.com/Game }
using { /Verse.org/Random }
using { /UnrealEngine.com/Temporary/SpatialMath }

# See https://dev.epicgames.com/documentation/en-us/uefn/create-your-own-device-in-verse for how to create a verse device.

# A Verse-authored creative device that can be placed in a level
player_map := [player]int
game_rule_device := class(creative_device):

    @editable
    BiplaneDevice<public> : []vehicle_spawner_biplane_device = array{}

    @editable
    HeliDevice<public> : []vehicle_spawner_helicopter_device = array{}

    @editable
    HammerheadChoppa<public> : []vehicle_spawner_hammerhead_choppa_device = array{}

    var weather : int = 0

    var Teams : []team = array{}

    var Reddoor1_stat : int = 0

    var Reddoor2_stat : int = 0

    var Reddoor3_stat : int = 0

    var Reddoor4_stat : int = 0

    var Reddoor5_stat : int = 0

    var Reddoor6_stat : int = 0

    var Bluedoor1_stat : int = 0

    var Bluedoor2_stat : int = 0

    var Bluedoor3_stat : int = 0

    var Bluedoor4_stat : int = 0

    var Bluedoor5_stat : int = 0

    var Bluedoor6_stat : int = 0

    @editable
    ItemGranter : item_granter_device = item_granter_device{}

    @editable
    RedHeli1_button : button_device = button_device{}

    @editable
    RedHeli1_sequence : cinematic_sequence_device = cinematic_sequence_device{}

    @editable
    RedHeli2_button : button_device = button_device{}

    @editable
    RedHeli2_sequence : cinematic_sequence_device = cinematic_sequence_device{}

    @editable
    RedHeli3_button : button_device = button_device{}

    @editable
    RedHeli3_sequence : cinematic_sequence_device = cinematic_sequence_device{}

    @editable
    BlueHeli1_button : button_device = button_device{}

    @editable
    BlueHeli1_sequence : cinematic_sequence_device = cinematic_sequence_device{}

    @editable
    BlueHeli2_button : button_device = button_device{}

    @editable
    BlueHeli2_sequence : cinematic_sequence_device = cinematic_sequence_device{}

    @editable
    BlueHeli3_button : button_device = button_device{}

    @editable
    BlueHeli3_sequence : cinematic_sequence_device = cinematic_sequence_device{}

    @editable
    RedHeli1 : creative_prop = creative_prop{}

    @editable
    RedHeli2 : creative_prop = creative_prop{}

    @editable
    RedHeli3 : creative_prop = creative_prop{}

    @editable
    BlueHeli1 : creative_prop = creative_prop{}

    @editable
    BlueHeli2 : creative_prop = creative_prop{}

    @editable
    BlueHeli3 : creative_prop = creative_prop{}

    var OriginPosition : transform = transform{}

    var OriginRotation : rotation = rotation{}

    var OriginPosition2 : transform = transform{}

    var OriginRotation2 : rotation = rotation{}

    var Su33OriginPosition : transform = transform{}

    var Su33OriginRotation : rotation = rotation{}

    var Su332OriginPosition : transform = transform{}

    var Su332OriginRotation : rotation = rotation{}

    var Heli1OriginPosition : transform = transform{}

    var Heli1OriginRotation : rotation = rotation{}

    var Heli2OriginPosition : transform = transform{}

    var Heli2OriginRotation : rotation = rotation{}

    var Heli3OriginPosition : transform = transform{}

    var Heli3OriginRotation : rotation = rotation{}

    var Heli4OriginPosition : transform = transform{}

    var Heli4OriginRotation : rotation = rotation{}

    # 得点管理用map
    # チーム マップのマップ。キーはチームで、値はプレイの
    # マップ->int キー/値のペア
    var TeamMap : [team]int = map{}

    OnBegin<override>()<suspends> : void = 
        var weathernum : int = 0

        AllPlayer : []player = GetPlayspace().GetPlayers()

        set Teams = GetPlayspace().GetTeamCollection().GetTeams()
 
        for(BiplaneDevices : BiplaneDevice):
            #バイプレーンのイベント発生まで待機
            spawn{RespawnBiplain(BiplaneDevices)}
 
        for(HeliDevices : HeliDevice):
            #バイプレーンのイベント発生まで待機
            spawn{RespawnHeli(HeliDevices)}
 
        for(HammerheadChoppas : HammerheadChoppa):
            #バイプレーンのイベント発生まで待機
            spawn{RespawnHammerChappa(HammerheadChoppas)}

        RedHeli1_button.InteractedWithEvent.Subscribe(RedHeli1MoveDisable)

        RedHeli1_sequence.StoppedEvent.Subscribe(RedHeli1MoveEnable)

        RedHeli2_button.InteractedWithEvent.Subscribe(RedHeli2MoveDisable)

        RedHeli2_sequence.StoppedEvent.Subscribe(RedHeli2MoveEnable)

        BlueHeli1_button.InteractedWithEvent.Subscribe(BlueHeli1MoveDisable)

        BlueHeli1_sequence.StoppedEvent.Subscribe(BlueHeli1MoveEnable)

        BlueHeli2_button.InteractedWithEvent.Subscribe(BlueHeli2MoveDisable)

        BlueHeli2_sequence.StoppedEvent.Subscribe(BlueHeli2MoveEnable)
        
        RedHeli1_button.InteractedWithEvent.Subscribe(MoveRedHeli1)

        RedHeli2_button.InteractedWithEvent.Subscribe(MoveRedHeli2)

        RedHeli3_button.InteractedWithEvent.Subscribe(MoveRedHeli3)

        BlueHeli1_button.InteractedWithEvent.Subscribe(MoveBlueHeli1)

        BlueHeli2_button.InteractedWithEvent.Subscribe(MoveBlueHeli2)

        BlueHeli3_button.InteractedWithEvent.Subscribe(MoveBlueHeli3)

        BlueHeli2_sequence.StoppedEvent.Subscribe(BlueHeli2MoveEnable)
        
        # ゲームに参加した新しいプレイヤーにサブスクライブします。
        GetPlayspace().PlayerAddedEvent().Subscribe(GrantWeapon)
        
    GrantWeapon(InPlayer : agent) : void =
        ItemGranter.GrantItem(InPlayer)
    
    MoveRedHeli1(Agent : agent) : void =
        set Heli1OriginPosition = RedHeli1.GetTransform()

        set Heli1OriginRotation = Heli1OriginPosition.Rotation

        StartPosition := vector3{X := -3437.0, Y := -3347.0, Z := -1227.0}
        AdjustedRotation := rotation{}

        if(RedHeli1.TeleportTo[StartPosition, AdjustedRotation]):
            Print("TeleportTo ON")
            RedHeli1_sequence.Play()

            RedHeli1_sequence.StoppedEvent.Subscribe(MoveRedHeli1Origin)
            
    MoveRedHeli1Origin() : void =

        if(RedHeli1.TeleportTo[Heli1OriginPosition.Translation, Heli1OriginRotation]):
    
    MoveRedHeli2(Agent : agent) : void =
        set Heli2OriginPosition = RedHeli2.GetTransform()

        set Heli2OriginRotation = Heli2OriginPosition.Rotation

        StartPosition := vector3{X := -4279.111228, Y := -3299.844577, Z := 10226.614305}
        AdjustedRotation := rotation{}

        #if(RedHeli2.TeleportTo[StartPosition, AdjustedRotation]):
            Print("TeleportTo ON")
            RedHeli2_sequence.Play()

            RedHeli2_sequence.StoppedEvent.Subscribe(MoveRedHeli2Origin)
            
    MoveRedHeli2Origin() : void =

        if(RedHeli2.TeleportTo[Heli2OriginPosition.Translation, Heli2OriginRotation]):
    
    MoveRedHeli3(Agent : agent) : void =
        set Heli3OriginPosition = RedHeli3.GetTransform()

        set Heli3OriginRotation = Heli3OriginPosition.Rotation

        StartPosition := vector3{X := -3437.0, Y := -3347.0, Z := -1227.0}
        AdjustedRotation := rotation{}

        if(RedHeli3.TeleportTo[StartPosition, AdjustedRotation]):
            Print("TeleportTo ON")
            RedHeli3_sequence.Play()

            RedHeli3_sequence.StoppedEvent.Subscribe(MoveRedHeli3Origin)
            
    MoveRedHeli3Origin() : void =

        if(RedHeli3.TeleportTo[Heli3OriginPosition.Translation, Heli3OriginRotation]):
    
    MoveBlueHeli1(Agent : agent) : void =
        set Heli4OriginPosition = BlueHeli1.GetTransform()

        set Heli4OriginRotation = Heli4OriginPosition.Rotation

        StartPosition := vector3{X := -3437.0, Y := -3347.0, Z := -1227.0}
        AdjustedRotation := rotation{}

        if(BlueHeli1.TeleportTo[StartPosition, AdjustedRotation]):
            Print("TeleportTo ON")
            BlueHeli1_sequence.Play()

            BlueHeli1_sequence.StoppedEvent.Subscribe(MoveBlueHeli1Origin)
            
    MoveBlueHeli1Origin() : void =

        if(BlueHeli1.TeleportTo[Heli4OriginPosition.Translation, Heli4OriginRotation]):
    
    MoveBlueHeli2(Agent : agent) : void =
        set Heli4OriginPosition = BlueHeli2.GetTransform()

        set Heli4OriginRotation = Heli4OriginPosition.Rotation

        StartPosition := vector3{X := 1062.41756, Y := -3299.844577, Z := 4814.611728}
        AdjustedRotation := rotation{}

        #if(BlueHeli2.TeleportTo[StartPosition, AdjustedRotation]):
            Print("TeleportTo ON")
            BlueHeli2_sequence.Play()

            BlueHeli2_sequence.StoppedEvent.Subscribe(MoveBlueHeli2Origin)
            
    MoveBlueHeli2Origin() : void =

        if(BlueHeli2.TeleportTo[Heli4OriginPosition.Translation, Heli4OriginRotation]):
    
    MoveBlueHeli3(Agent : agent) : void =
        set Heli4OriginPosition = BlueHeli3.GetTransform()

        set Heli4OriginRotation = Heli3OriginPosition.Rotation

        StartPosition := vector3{X := -3437.0, Y := -3347.0, Z := -1227.0}
        AdjustedRotation := rotation{}

        if(BlueHeli3.TeleportTo[StartPosition, AdjustedRotation]):
            Print("TeleportTo ON")
            BlueHeli3_sequence.Play()

            BlueHeli3_sequence.StoppedEvent.Subscribe(MoveBlueHeli3Origin)
            
    MoveBlueHeli3Origin() : void =

        if(BlueHeli1.TeleportTo[Heli4OriginPosition.Translation, Heli4OriginRotation]):

    RespawnBiplain(planes:vehicle_spawner_biplane_device)<suspends>:void =
        loop:
            #どれかのプレイヤーが自分が乗っているバイプレーンから降りるまで待機
            planes.AgentExitsVehicleEvent.Await()
            Sleep(9.0)
            planes.DestroyVehicle()
            break

    RespawnHeli(helis:vehicle_spawner_helicopter_device)<suspends>:void =
        loop:
            #どれかのプレイヤーが自分が乗っているバイプレーンから降りるまで待機
            helis.AgentExitsVehicleEvent.Await()
            Sleep(9.0)
            helis.DestroyVehicle()
            break

    RespawnHammerChappa(hammerchappas:vehicle_spawner_hammerhead_choppa_device)<suspends>:void =
        loop:
            #どれかのプレイヤーが自分が乗っているバイプレーンから降りるまで待機
            hammerchappas.AgentExitsVehicleEvent.Await()
            Sleep(9.0)
            hammerchappas.DestroyVehicle()
            break

    RedHeli1MoveDisable(Agent : agent) : void =
            RedHeli1_button.Disable()
    
    RedHeli1MoveEnable() : void =
        RedHeli1_button.Enable()

    RedHeli2MoveDisable(Agent : agent) : void =
        RedHeli2_button.Disable()
    
    RedHeli2MoveEnable() : void =
        RedHeli2_button.Enable()

    BlueHeli1MoveDisable(Agent : agent) : void =
        BlueHeli1_button.Disable()
    
    BlueHeli1MoveEnable() : void =
        BlueHeli1_button.Enable()

    BlueHeli2MoveDisable(Agent : agent) : void =
        BlueHeli2_button.Disable()
    
    BlueHeli2MoveEnable() : void =
        BlueHeli2_button.Enable()